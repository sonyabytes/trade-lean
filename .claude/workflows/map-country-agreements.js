export const meta = {
  name: 'map-country-agreements',
  description: 'Find every public trade agreement a country is party to, extract formalizable provisions from official texts, and adversarially verify them',
  whenToUse: 'Country-by-country mapping of trade agreements into the TradeLean repo. args: {country, skipOriginFor?, knownIds?, scope?, criticRounds?}',
  phases: [
    { title: 'Discover', detail: 'one finder per source category' },
    { title: 'Complete', detail: 'critic finds missing items and duplicates, until dry' },
    { title: 'Extract', detail: 'one agent per agreement reads the official text' },
    { title: 'Verify', detail: 'one adversarial checker per agreement' },
  ],
}

const COUNTRY = (args && args.country) || 'Canada'
const SKIP_ORIGIN = (args && args.skipOriginFor) || []
const KNOWN = (args && args.knownIds) || []
const SCOPE = (args && args.scope) || ''
const CRITIC_ROUNDS = (args && args.criticRounds) || 3

const CATEGORIES = ['fta', 'investment', 'wto', 'plurilateral', 'internal', 'sectoral', 'cooperation', 'other']
const STATUSES = ['inForce', 'provisional', 'signed', 'terminated', 'superseded']

const ITEM = {
  type: 'object',
  properties: {
    id: { type: 'string', description: 'short lowercase ascii id, letters/digits/hyphens' },
    name: { type: 'string', description: 'official title' },
    category: { type: 'string', enum: CATEGORIES },
    status: { type: 'string', enum: STATUSES },
    parties: { type: 'array', items: { type: 'string' } },
    inForceDate: { type: ['string', 'null'], description: 'ISO date, or null' },
    officialTextUrl: { type: ['string', 'null'] },
    listingUrl: { type: 'string', description: 'official page that lists this agreement' },
    note: { type: 'string' },
  },
  required: ['id', 'name', 'category', 'status', 'parties', 'inForceDate', 'officialTextUrl', 'listingUrl', 'note'],
}
const LIST = { type: 'object', properties: { items: { type: 'array', items: ITEM } }, required: ['items'] }

const COMMON = `Use WebSearch and WebFetch (load them with ToolSearch if needed). Prefer official sources: the government of ${COUNTRY}, wto.org, the agreement's own secretariat, UNCTAD Investment Policy Hub (investmentpolicy.unctad.org) for lists. Never guess: an item needs a source page that lists it. Exclude agreements still under negotiation, tax treaties, air transport agreements and social security agreements. Include signed-but-not-in-force and terminated/superseded agreements with the right status, since the map should be complete.${SCOPE ? `\n\nSCOPE FOR THIS RUN (overrides the lists above where they conflict): ${SCOPE}` : ''}`

const FINDERS = [
  { key: 'fta', prompt: `List EVERY free trade agreement / economic partnership agreement ${COUNTRY} is or was party to (bilateral and plurilateral, including modernized versions as separate items only if the old one was superseded). Category "fta".` },
  { key: 'investment', prompt: `List EVERY bilateral investment treaty / Foreign Investment Promotion and Protection Agreement (FIPA) ${COUNTRY} is or was party to. Category "investment". Check both the government list and the UNCTAD Investment Policy Hub country page; reconcile them.` },
  { key: 'wto', prompt: `List every WTO agreement binding ${COUNTRY}, as SEPARATE items: the Marrakesh Agreement, each Annex 1A goods agreement (GATT 1994, Agriculture, SPS, TBT, TRIMs, Anti-Dumping, Customs Valuation, Preshipment Inspection, Rules of Origin, Import Licensing, Subsidies and Countervailing Measures, Safeguards, Trade Facilitation), GATS, TRIPS, the DSU, the TPRM; category "wto". Then the plurilateral and sectoral WTO agreements ${COUNTRY} has joined (e.g. Government Procurement Agreement, Trade in Civil Aircraft, Information Technology Agreement, Fisheries Subsidies, any joint-statement agreements in force), category "plurilateral". Confirm membership for each on wto.org.` },
  { key: 'internal', prompt: `List every INTERNAL (domestic, sub-national) trade agreement in ${COUNTRY}: agreements between the national and/or regional governments that govern trade inside the country (e.g. for Canada: the Canadian Free Trade Agreement and its predecessor the Agreement on Internal Trade, the New West Partnership Trade Agreement, the Ontario–Quebec Trade and Cooperation Agreement, Atlantic procurement agreements). Category "internal". Parties are the governments involved.` },
  { key: 'other', prompt: `List every OTHER public trade instrument ${COUNTRY} is party to that is not a full FTA, investment treaty or WTO agreement: labour cooperation and environmental cooperation agreements that accompany FTAs (category "cooperation"), mutual recognition agreements on conformity assessment, government procurement agreements outside the WTO, sectoral trade agreements (wine and spirits, softwood lumber, automotive, agriculture), and trade and economic cooperation framework arrangements (category "sectoral" or "other"). Only treaty-level or officially published instruments.` },
]

phase('Discover')
const found = await parallel(FINDERS.map(f => () => agent(
  `${f.prompt}\n\n${COMMON}\n\nReturn every item you can confirm. One item per agreement.`,
  { label: `find:${f.key}`, phase: 'Discover', schema: LIST, agentType: 'general-purpose' })))

const norm = s => s.toLowerCase().replace(/[^a-z0-9]/g, '')
const byKey = new Map()
const addItem = it => {
  const k = norm(it.id)
  if (!byKey.has(k)) byKey.set(k, it)
}
found.filter(Boolean).forEach(r => r.items.forEach(addItem))
FINDERS.forEach((f, i) => { if (!found[i]) log(`finder ${f.key} failed; its category relies on the critic`) })
log(`${byKey.size} candidate agreements after discovery`)

phase('Complete')
const CRITIC = {
  type: 'object',
  properties: {
    missing: { type: 'array', items: ITEM },
    duplicates: { type: 'array', items: { type: 'object', properties: { keep: { type: 'string' }, drop: { type: 'string' }, reason: { type: 'string' } }, required: ['keep', 'drop', 'reason'] } },
    wrongStatus: { type: 'array', items: { type: 'object', properties: { id: { type: 'string' }, status: { type: 'string', enum: STATUSES }, evidence: { type: 'string' } }, required: ['id', 'status', 'evidence'] } },
  },
  required: ['missing', 'duplicates', 'wrongStatus'],
}
let dry = 0
for (let round = 1; round <= CRITIC_ROUNDS && dry < 1; round++) {
  const current = [...byKey.values()].map(i => ({ id: i.id, name: i.name, category: i.category, status: i.status }))
  const c = await agent(
    `You are a completeness critic for a map of every public trade agreement ${COUNTRY} is party to (FTAs, investment treaties/FIPAs, WTO and plurilateral agreements, internal trade agreements, cooperation/sectoral instruments). Current list:\n${JSON.stringify(current)}\n\n1. Find agreements MISSING from the list: search the official lists again from different angles (by partner country, by year, by category). Return them as full items.\n2. Flag DUPLICATES (same agreement under two ids): keep the better id.\n3. Flag items whose STATUS is wrong (e.g. listed in force but terminated or superseded), with evidence.\n\n${COMMON}\nReturn empty arrays if the list is complete and correct.`,
    { label: `critic:round${round}`, phase: 'Complete', schema: CRITIC, agentType: 'general-purpose' })
  if (!c) { log(`critic round ${round} failed`); break }
  const before = byKey.size
  c.duplicates.forEach(d => { if (byKey.has(norm(d.keep))) byKey.delete(norm(d.drop)) })
  c.wrongStatus.forEach(w => { const it = byKey.get(norm(w.id)); if (it) { it.status = w.status; it.note = `${it.note} | status corrected: ${w.evidence}` } })
  c.missing.forEach(addItem)
  const added = byKey.size - before + c.duplicates.length
  log(`critic round ${round}: +${c.missing.length} missing, ${c.duplicates.length} duplicates, ${c.wrongStatus.length} status fixes`)
  if (c.missing.length === 0 && c.duplicates.length === 0) dry++
}

const all = [...byKey.values()]
const inForce = all.filter(i => i.status === 'inForce' || i.status === 'provisional')
// A workflow may start at most 1000 agents; extraction costs 2 per agreement.
// Past that, extract the most central categories first and log the rest.
const PRIORITY = ['fta', 'investment', 'wto', 'plurilateral', 'internal', 'sectoral', 'cooperation', 'other']
const MAX_EXTRACT = Math.floor((990 - FINDERS.length - CRITIC_ROUNDS) / 2)
const ranked = [...inForce].sort((a, b) => PRIORITY.indexOf(a.category) - PRIORITY.indexOf(b.category))
const active = ranked.slice(0, MAX_EXTRACT)
const capped = ranked.slice(MAX_EXTRACT)
if (capped.length) log(`agent cap: ${capped.length} in-force items kept status-only without extraction: ${capped.map(i => i.id).join(', ')}`)
log(`${all.length} agreements mapped; ${active.length} in force get full extraction; ${all.length - active.length} kept as status-only records`)

const STANDARD_KEYS = `Use these standard keys when they apply, so agreements can be compared (add your own snake_case keys for other numeric provisions):
- any agreement: term.initial_years, term.withdrawal_notice_months, term.survival_years (sunset clause after termination), amendment.entry_into_force_days
- dispute settlement: dispute.consultation_days (before a panel can be requested), dispute.panel_report_days, dispute.appeal_days, dispute.compliance_period_days
- investment: isds.available (flag), isds.cooling_off_months, isds.notice_of_intent_days, isds.limitation_years, protection.national_treatment (flag), protection.mfn (flag), protection.fair_equitable_treatment (flag), protection.expropriation_compensation (flag), protection.free_transfers (flag)
- procurement: procurement.threshold.goods_central, procurement.threshold.services_central, procurement.threshold.construction_central, procurement.threshold.goods_subcentral, ... (unit = the currency or SDR as written)
- trade remedies / goods: safeguard.max_duration_years, antidumping.sunset_years, antidumping.de_minimis_margin_percent, antidumping.negligible_volume_percent, tariff.phaseout_max_years
- IP: ip.copyright_term_years, ip.patent_term_years, ip.trademark_renewal_years, ip.industrial_design_term_years
- internal trade: parties.count, procurement thresholds as above with the government level in the key`

const PROVISION = {
  type: 'object',
  properties: {
    key: { type: 'string' },
    kind: { type: 'string', enum: ['duration', 'amount', 'percent', 'count', 'flag'] },
    value: { type: 'number', description: 'flags: 1 present, 0 explicitly absent' },
    unit: { type: 'string', description: 'days|months|years|percent|count|bool|CAD|USD|EUR|SDR|...' },
    description: { type: 'string' },
    article: { type: 'string' },
    quote: { type: 'string', description: 'verbatim text from the agreement, at most 30 words' },
    sourceUrl: { type: 'string' },
  },
  required: ['key', 'kind', 'value', 'unit', 'description', 'article', 'quote', 'sourceUrl'],
}
const EXTRACT = {
  type: 'object',
  properties: {
    id: { type: 'string' },
    officialTextUrl: { type: ['string', 'null'] },
    inForceDate: { type: ['string', 'null'] },
    parties: { type: 'array', items: { type: 'string' } },
    provisions: { type: 'array', items: PROVISION },
    gaps: { type: 'array', items: { type: 'string' }, description: 'what could not be read or confirmed' },
  },
  required: ['id', 'officialTextUrl', 'inForceDate', 'parties', 'provisions', 'gaps'],
}
const VERIFY = {
  type: 'object',
  properties: {
    verdicts: { type: 'array', items: { type: 'object', properties: {
      key: { type: 'string' },
      status: { type: 'string', enum: ['confirmed', 'corrected', 'refuted', 'unverifiable'] },
      correctedValue: { type: ['number', 'null'] },
      correctedArticle: { type: ['string', 'null'] },
      evidence: { type: 'string' },
    }, required: ['key', 'status', 'correctedValue', 'correctedArticle', 'evidence'] } },
    inForceDateOk: { type: 'boolean' },
    correctedInForceDate: { type: ['string', 'null'] },
  },
  required: ['verdicts', 'inForceDateOk', 'correctedInForceDate'],
}

const results = await pipeline(active,
  (it) => agent(
    `Extract the formalizable provisions of this agreement from its OFFICIAL TEXT, for a Lean 4 formalization.\nAgreement: ${JSON.stringify(it)}\nCountry being mapped: ${COUNTRY}.\n\nA provision is formalizable when it has a number or a yes/no answer: deadlines, durations, thresholds, percentages, counts, and the presence or absence of core obligations. Every provision needs the article and a short verbatim quote from the text you actually read. Never guess; if the text is unavailable, say so in gaps and return only what an official summary quotes verbatim.\n${SKIP_ORIGIN.includes(it.id) ? 'Skip rules of origin (already formalized in the repo).\n' : ''}\n${STANDARD_KEYS}\n\nAim for completeness over the numeric provisions of the main text; annex tariff schedules are out of scope.`,
    { label: `extract:${it.id}`, phase: 'Extract', schema: EXTRACT, agentType: 'general-purpose' }),
  (ex, it) => ex && agent(
    `Adversarially verify these provisions extracted from "${it.name}" (${COUNTRY}). Open the official text yourself (start from ${ex.officialTextUrl || it.officialTextUrl || it.listingUrl}) and try to REFUTE each one: wrong number, wrong unit, wrong article, quote not in the text, or provision applies only in a narrower case than described. For each key return confirmed, corrected (with the right value/article), refuted, or unverifiable. Default to unverifiable when you cannot find the passage. Also check the in-force date (${ex.inForceDate}).\n\nProvisions:\n${JSON.stringify(ex.provisions)}`,
    { label: `verify:${it.id}`, phase: 'Verify', schema: VERIFY, agentType: 'general-purpose' })
    .then(v => ({ ex, v }), e => ({ ex, v: null, error: String(e) })),
)

const out = []
const dropped = []
active.forEach((it, i) => {
  const r = results[i]
  if (!r || !r.ex) { out.push({ ...it, provisions: [], gaps: ['extraction failed'], verified: false }); return }
  const { ex, v } = r
  const verdicts = new Map(((v && v.verdicts) || []).map(x => [x.key, x]))
  const provisions = []
  ex.provisions.forEach(p => {
    const vd = verdicts.get(p.key)
    if (!vd) { provisions.push({ ...p, verification: 'unchecked' }); return }
    if (vd.status === 'refuted') { dropped.push({ id: it.id, key: p.key, evidence: vd.evidence }); return }
    if (vd.status === 'corrected') {
      provisions.push({ ...p, value: vd.correctedValue ?? p.value, article: vd.correctedArticle ?? p.article, verification: 'corrected', evidence: vd.evidence })
      return
    }
    provisions.push({ ...p, verification: vd.status, evidence: vd.evidence })
  })
  out.push({
    ...it,
    officialTextUrl: ex.officialTextUrl || it.officialTextUrl,
    inForceDate: v && !v.inForceDateOk && v.correctedInForceDate ? v.correctedInForceDate : (ex.inForceDate || it.inForceDate),
    parties: ex.parties.length ? ex.parties : it.parties,
    provisions,
    gaps: ex.gaps,
    verified: !!v,
  })
})
all.filter(i => !(i.status === 'inForce' || i.status === 'provisional')).forEach(i => out.push({ ...i, provisions: [], gaps: [], verified: false }))
capped.forEach(i => out.push({ ...i, provisions: [], gaps: ['not extracted: workflow agent cap'], verified: false }))

const count = s => out.reduce((n, a) => n + a.provisions.filter(p => p.verification === s).length, 0)
log(`provisions: ${count('confirmed')} confirmed, ${count('corrected')} corrected, ${count('unverifiable')} unverifiable, ${count('unchecked')} unchecked, ${dropped.length} refuted and dropped`)
return { country: COUNTRY, agreements: out, dropped }
