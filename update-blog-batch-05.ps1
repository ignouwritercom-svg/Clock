# Blog-only body_html updates. Windows PowerShell 5.1 / PowerShell 7.
# Run from the existing Docker Compose project directory.
# Default = preview only. -Apply = backup, then transactionally update five articles.
[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker CLI not found in this PowerShell session.'
}
$dbId = & docker compose ps --status running -q db
if ($LASTEXITCODE -ne 0 -or -not $dbId) {
    throw 'No running db service found. Run from the correct existing Compose project folder.'
}

$sql = @'
BEGIN;
CREATE TEMP TABLE editorial_patch (
    slug text PRIMARY KEY,
    body_html text NOT NULL
) ON COMMIT DROP;

INSERT INTO editorial_patch (slug, body_html) VALUES ('beginner-guide-to-personal-finance', $article$
<p>Personal finance describes the way individuals and households manage income, expenses, savings, borrowing and longer-term financial obligations. Understanding these subjects can make financial information less confusing. An introductory guide cannot establish which financial products or decisions are suitable for a particular person, but it can explain the terms and records that help people understand their own circumstances.</p>
<h2>Understand income and the money available to spend</h2>
<p>Start by distinguishing gross income from the amount actually received after applicable deductions. The exact deductions depend on the source of the income, employment arrangement and local rules. Someone with a regular salary may receive similar amounts each month, while someone working on independent projects may receive different amounts at different times.</p>
<p>For a basic financial record, note confirmed income, the date it is received and any amount that has already been committed to a specific obligation. Do not treat a possible future payment as money that is currently available. This distinction becomes particularly important if an income source is irregular.</p>
<h2>Learn how a budget organizes information</h2>
<p>A budget lists expected income and expenses for a chosen period. It can include routine commitments such as housing and utilities, everyday purchases such as groceries and transportation, and occasional expenses such as repairs or scheduled payments. A record of actual transactions shows how the expected figures compare with what happened.</p>
<p>For example, consider a fictional household that receives 30,000 currency units in a month and records 24,000 units in expenses. The numerical difference is 6,000 units. This calculation alone does not show whether all future bills have been accounted for, whether some of the money is already needed for an upcoming obligation or whether the household faces other financial commitments.</p>
<h2>Distinguish recurring expenses from occasional obligations</h2>
<p>Some bills occur at regular intervals, while others appear only occasionally. A monthly overview can seem complete if it omits annual fees or planned repairs. A calendar or other record of due dates can provide additional context by showing when money will be required, including obligations outside the current month.</p>
<p>People whose income varies can find it useful to see the timing of both receipts and payments. The timing matters because sufficient income over several months does not always mean that money is available on a particular bill's due date. A cash flow record describes this relationship more precisely than a single annual total.</p>
<h2>Understand the purpose of emergency savings</h2>
<p>An emergency fund is money set aside for unexpected expenses or interruptions in income. Examples can include an urgent repair or an unplanned bill. Its role differs from money already allocated to a predictable purchase. The amount that would be appropriate depends on an individual's responsibilities, income stability and other resources, so there is no universal amount that this guide can establish for every reader.</p>
<p>The <a href="https://www.consumerfinance.gov/an-essential-guide-to-building-an-emergency-fund/">Consumer Financial Protection Bureau's emergency fund guide</a> explains this concept in more detail. Financial institutions and applicable protections vary by country, so check the terms and regulatory arrangements relevant to the account being considered.</p>
<h2>Know the basic terms used in borrowing</h2>
<p>The principal is the amount borrowed. Interest is a cost associated with borrowing, while fees may be charged for particular services or contractual events. A repayment schedule describes amounts and dates that apply to the loan. The total cost depends on the agreement, payment behavior and the applicable terms.</p>
<p>For example, two borrowing offers may have similar monthly payments but different repayment periods or fees. Comparing only one monthly figure will not reveal the complete cost. Read the actual terms, including whether the interest rate can change and what happens if a payment is missed. Seek qualified guidance if you are having difficulty understanding an existing obligation.</p>
<h2>Distinguish saving from investing</h2>
<p>Saving and investing both involve setting aside resources, but they are not identical. An investment can change in value and may result in losses. Common categories include shares, bonds and funds, each with its own features and risks. Terms such as liquidity, fees and risk describe important aspects of an investment rather than guaranteeing a particular result.</p>
<p>The <a href="https://www.investor.gov/introduction-investing/investing-basics/investment-products">Investor.gov overview of investment products</a> provides a general explanation of these concepts in a US regulatory context. Tax rules, protections and available products vary across jurisdictions. This article does not recommend a particular investment, allocation or borrowing decision.</p>
<h2>Maintain records that you can verify</h2>
<ul><li>Keep track of income actually received and bills that are due.</li><li>Distinguish transactions that are confirmed from amounts that are only anticipated.</li><li>Review statements and records for errors or unfamiliar items.</li><li>Keep important agreements and account information in an appropriate location.</li><li>Ask for qualified local financial advice when making significant decisions that require individual assessment.</li></ul>
<p>Financial literacy begins with understanding the information that relates to your situation and recognizing the limits of a general explanation. A clear record of income, expenses, obligations and savings can make financial conversations more useful. Specific decisions about debt, insurance, investments or long-term planning should take account of individual circumstances and the rules that apply where the person lives.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-credit-scores', $article$
<p>A credit score is a number produced by a scoring model using information about a person's credit history. It is intended to help assess aspects of credit risk, such as the likelihood that a borrower will meet repayment obligations. A score is not a complete description of someone's financial situation, and the way it is calculated and used can vary across countries, lenders and scoring systems.</p>
<h2>Understand the difference between a credit report and a score</h2>
<p>A credit report contains recorded information about credit accounts and related activity. Depending on the reporting system, this may include the status of accounts, payment records and other information supplied by participating organizations. A credit score is a separate result calculated using data from such records.</p>
<p>Think of a report as a collection of relevant information and the score as the output of a particular model that evaluates it. Reviewing only the score does not show every item in the report. If an account has been recorded incorrectly, the underlying information may need attention rather than simply observing the resulting number.</p>
<h2>Why might a person have more than one score?</h2>
<p>Different organizations may collect different information, and scoring models can use that information in different ways. A lender assessing one type of borrowing may use a model that is not identical to the one used by another lender. Scores also change when new information becomes available or the calculation date changes.</p>
<p>For these reasons, do not assume that a number shown in one service will be the same number another organization uses. Score ranges and the descriptions attached to them also depend on the particular system. The US Consumer Financial Protection Bureau (CFPB) explains these differences in its <a href="https://www.consumerfinance.gov/ask-cfpb/what-is-a-credit-score-en-315/">credit score overview</a>.</p>
<h2>What information can influence a credit score?</h2>
<p>Factors used by many models include records of payments, amounts currently owed, the history and types of credit accounts, use of available credit and applications for new credit. The importance assigned to each factor depends on the model and circumstances. A general article cannot calculate how many points an individual action will add or remove.</p>
<p>For example, one model may consider the relationship between a revolving balance and its available credit limit. Another factor may relate to how long the account history has been recorded. These are descriptions of types of information, not instructions to open, retain or close a particular account.</p>
<h2>How lenders may use credit information</h2>
<p>A lender may use a credit report or score as part of assessing an application. Other factors, such as the type of product, application information, income or affordability requirements, can also influence its decision. The actual process depends on the lender and the applicable regulatory framework.</p>
<p>A score by itself does not guarantee approval, a particular borrowing limit or a specified interest rate. If an organization uses credit information in another context, such as renting property or insurance, its permitted uses and responsibilities can vary under local rules. Ask the relevant organization how the information applies to your particular situation.</p>
<h2>Reviewing a credit report</h2>
<p>Use a recognized credit reporting service or another authorized source applicable to your country when accessing a report. Check that personal details and recorded accounts correspond to information you recognize. Look at any entries you do not understand and compare them with your own financial records where possible.</p>
<p>If you discover an apparent error, review the reporting organization's established dispute or correction process and gather relevant supporting information. Reporting systems have different procedures and timelines, so consult trustworthy local guidance. Avoid paying an unknown person who promises to remove accurate information or guarantee an immediate change in your score.</p>
<h2>Understand why scores change</h2>
<p>Credit information is not a static record. An account may be updated, a reporting error may be corrected or additional information may become available. A different provider may also calculate a score with a different model. Consequently, a change in a displayed score does not automatically identify which single event caused it.</p>
<p>When reviewing a change, record the source of the score, the date and the associated report if available. This helps distinguish a comparison over time within the same scoring system from a comparison between different systems. For an unexplained issue, contact the relevant source or seek qualified assistance.</p>
<h2>Common misconceptions about credit scoring</h2>
<ul><li>A person does not necessarily have only one credit score.</li><li>Score ranges and thresholds are not identical everywhere.</li><li>A score is not a promise that an application will be approved.</li><li>Exact score changes cannot be predicted reliably from general tips.</li><li>Credit reports and scores require different kinds of review.</li></ul>
<h2>Use the information as one part of financial understanding</h2>
<p>Read the <a href="https://www.consumerfinance.gov/ask-cfpb/what-is-the-difference-between-a-credit-report-and-a-credit-score-en-2069/">CFPB explanation of credit reports and credit scores</a> for additional background on the US system. Local reporting services and consumer rights differ, so consult an appropriate source for your own jurisdiction. Credit scoring is most understandable when you know which model or source is involved, what information is recorded and how a particular organization uses it. Significant borrowing decisions require consideration of the actual terms, costs and personal circumstances rather than a score in isolation.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-understand-insurance', $article$
<p>Insurance is a contractual arrangement under which an insurer provides specified protection for particular risks in exchange for a payment. Its purpose is not to cover every possible loss. Understanding an insurance policy starts with reading what the policy actually covers, who or what is insured, and which conditions apply if an insured event occurs.</p>
<h2>Identify the type and purpose of the insurance</h2>
<p>Insurance products may relate to property, vehicles, health, travel, life or other risks. Each type has its own terms, and even policies in the same category can provide different coverage. For example, a vehicle policy might address specified damage, liability to other people or other events depending on its terms.</p>
<p>When reading a policy, identify the risk the product is intended to cover and the party or property included. Do not assume that a familiar name or marketing description defines the complete coverage. The schedule, policy wording, endorsements and other documents can contain important details that affect the actual arrangement.</p>
<h2>Understand the premium</h2>
<p>A premium is the amount charged for insurance coverage. Depending on the policy, it may be paid at specified intervals or in another agreed manner. The amount paid does not necessarily indicate the amount that will be paid in response to a particular claim. Two policies with similar premiums may have very different limits, deductibles and exclusions.</p>
<p>Review how the premium is charged and whether there are additional fees associated with the policy. Note the applicable dates, renewal terms and payment arrangement. Local rules and the policy terms may determine what happens if a payment is late or missed, so consult the actual documents rather than assuming every product operates in the same way.</p>
<h2>Learn what a deductible means</h2>
<p>A deductible is an amount that may be the responsibility of the insured person under specified conditions before the insurer's share is calculated. The exact arrangement depends on the type of insurance and the policy wording. Some policies define different deductibles for different events, while others may handle costs differently.</p>
<p>As an illustrative example, suppose a hypothetical property policy covers a loss of 5,000 currency units and applies a deductible of 500 units to the event. If all other requirements are met and no additional limits or adjustments apply, the example leaves 4,500 units after the deductible. Real claims may involve additional rules, so this calculation is not a prediction of an actual insurance payment.</p>
<h2>Read coverage limits and sublimits</h2>
<p>A coverage limit describes the maximum payable under a specified part of the insurance arrangement, subject to the relevant conditions. A policy may have different limits for individual items, individual events or particular types of loss. Some policies also specify sublimits within an overall amount.</p>
<p>When comparing policy documents, identify which limit relates to the risk you are examining. A high overall figure may not apply in full to every kind of claim. Check how the policy defines the insured event and what expenses or losses are included in the relevant section.</p>
<h2>Look closely at exclusions and conditions</h2>
<p>An exclusion describes a situation, type of loss or other circumstance that is outside a specified part of the coverage. Conditions may describe requirements relating to notification, information provided to the insurer, maintenance or other responsibilities. These details can be just as important as the list of included events.</p>
<p>Read terms that define important words in the policy. A term may have a specific meaning within the document that is narrower than its everyday meaning. If a section is unclear, request clarification from the insurer or an authorized professional. Keep any relevant explanation with your policy records.</p>
<h2>Understand the claims process</h2>
<p>A claim is a request submitted to the insurer under the terms of the policy. The insurer evaluates the information and applicable coverage to determine the response. Procedures may include notification requirements, supporting documents and assessment of the loss or service.</p>
<p>Review the instructions for a claim before you need them. Keep the policy identifier and appropriate contact information accessible. If an event occurs, follow the instructions that apply to your situation and retain relevant records. Do not assume that submitting a claim automatically establishes that the event is covered or determines the amount payable.</p>
<h2>Compare policy documents on a consistent basis</h2>
<ul><li>Identify the insured risks, people or property.</li><li>Compare relevant coverage limits and deductibles.</li><li>Review exclusions, conditions and any additional endorsements.</li><li>Record premium arrangements and renewal dates.</li><li>Understand the notification and claim procedures.</li></ul>
<p>A comparison should consider the particular protection provided, not only the price displayed. For general definitions, the <a href="https://content.naic.org/consumer/how-does-insurance-work">National Association of Insurance Commissioners' consumer explanation</a> introduces common insurance terms in a US context. Insurance rules, available products and consumer protections vary by jurisdiction. This article provides general education, not a recommendation to purchase, cancel or change a particular policy. Seek qualified local guidance when evaluating how an insurance arrangement would apply to your own circumstances.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-online-payments', $article$
<p>Online payments allow people to exchange money or purchase goods and services through digital systems. They can involve cards, bank transfers, payment applications and other methods available in a particular country. Understanding how payments work can help you interpret transaction records, recognize what is being authorized and know where to seek assistance when a payment does not go as expected.</p>
<h2>How card payments work in everyday purchases</h2>
<p>When a merchant accepts a debit or credit card online, the payment information is processed through systems connected to the merchant and the relevant payment provider. Authorization means that the transaction has reached a stage at which the payment method has been checked and approved according to the system's process. Settlement and posting to an account may occur separately.</p>
<p>A debit card generally uses funds associated with a linked account, while a credit card involves a credit arrangement with the issuer. The actual timing, charges and available protections depend on the issuer, transaction and applicable rules. Review the terms of the payment method rather than assuming that two card types have identical arrangements.</p>
<h2>Bank transfer and account-based payment methods</h2>
<p>A bank transfer sends money between accounts using a payment system. The information required can vary between systems and may include a recipient identifier, account details or a reference. Transfer speed, limits, fees and the ability to reverse a transaction depend on the system and the circumstances of the payment.</p>
<p>For example, paying a known business invoice may involve including a reference so the business can match the transfer with its records. Verify that the account details and reference are correct using an established contact channel, especially when payment instructions unexpectedly change.</p>
<h2>Mobile payment applications and wallets</h2>
<p>Some applications let users make payments or send money using a linked card, bank account or balance within the service. The method used to fund the payment and the way recipients receive money depend on the particular service. Check whether funds remain as a balance in the application or are transferred elsewhere.</p>
<p>Before using an unfamiliar service, review its official information about accounts, fees, payment verification and support. The <a href="https://consumer.ftc.gov/articles/mobile-payment-apps-how-avoid-scam-when-you-use-one">FTC guide to mobile payment applications</a> explains common scam risks and basic protective steps in the context of widely used US services.</p>
<h2>What to check before confirming a payment</h2>
<ul><li>Confirm the identity of the merchant or intended recipient independently.</li><li>Review the currency, amount and any applicable additional charges.</li><li>Check whether the transaction is a single payment or part of a recurring arrangement.</li><li>Review the product, service or invoice associated with the payment.</li><li>Understand the way to contact the relevant provider if a problem arises.</li></ul>
<p>A payment confirmation screen may represent the final opportunity to review some of this information. If a name, amount or request does not match what you expected, pause and establish the reason before proceeding rather than approving it because another person asks you to act immediately.</p>
<h2>Recognize unfamiliar payment requests</h2>
<p>Scammers may impersonate businesses, relatives or service providers and request payments through familiar digital methods. A message can claim that a payment is needed to release a parcel, resolve an account problem or receive a promised reward. The request may look convincing even when the person making it is not genuine.</p>
<p>Use established contact information to verify unusual requests. Do not share passwords, authentication codes or account access in response to an unsolicited message. If you receive a payment or approval notification that does not correspond to an action you initiated, review your account through the provider's recognized application or website.</p>
<h2>Understand receipts and transaction status</h2>
<p>After a transaction, a merchant may issue an order confirmation, while the payment provider may display a separate transaction record. These documents serve different purposes. Keep useful records such as the order number, transaction reference, date and amount, without publishing unnecessary private payment information.</p>
<p>An entry marked pending may not represent the same stage as an entry that has been fully processed. Ask the relevant merchant or payment provider about unfamiliar statuses instead of repeating a payment merely because the first transaction has not yet appeared in the expected place.</p>
<h2>Know where to seek help with a problem</h2>
<p>If you believe an online payment is incorrect, unauthorized or associated with a scam, contact the appropriate payment provider or financial institution promptly through a verified channel. Keep relevant transaction records and communications. Different payment methods have different procedures for refunds, disputes and suspected fraud; recovery is not guaranteed.</p>
<p>When purchasing a product or service, review the seller's cancellation or refund terms and the applicable protections before making the payment. If a dispute occurs, follow the established process and be cautious of unknown people who promise to recover money in exchange for additional payments or access to your account.</p>
<h2>Make payment records part of your routine</h2>
<p>Review records periodically so unfamiliar entries are easier to notice. Keep contact information for the services you use and understand how to reach their support and security functions. Online payments are useful when their convenience is combined with clear information, independent verification and awareness of each method's limitations. Available products and consumer protections vary by location, so use guidance appropriate to the jurisdiction and payment provider involved.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-legal-contracts-basics', $article$
<p>A contract is an agreement that can create legally enforceable obligations between parties under the applicable law. Contracts appear in many everyday situations, including arrangements for goods, services, employment and property. Reading one carefully involves more than checking the total price or signature line. The important task is to understand what the document says each party will do, when it will do it and how changes or problems are handled.</p>
<h2>Identify the parties and the purpose of the agreement</h2>
<p>Start by locating the names and roles of the people or organizations involved. A service agreement might identify one party as the provider and another as the customer. Check whether the details accurately identify the intended parties, and understand whether someone is dealing personally or on behalf of an organization.</p>
<p>Read the part of the agreement that describes its purpose. This provides context for the obligations that follow. If a contract refers to additional documents, schedules or terms, identify them and obtain the versions that apply. Important obligations may be contained in those documents rather than solely in the first pages.</p>
<h2>Understand the scope of the work or exchange</h2>
<p>Look for a clear description of what is being supplied, performed or exchanged. For example, a website maintenance agreement could specify which pages or services are included, what support is provided and which tasks are outside the arrangement. A document with vague language may be difficult to interpret when expectations differ.</p>
<p>Consider the assumptions behind the arrangement. A service provider might need certain materials or access from the customer before work can begin. The customer might expect deliverables in a particular format. If the written description leaves these issues uncertain, discuss the matter and seek appropriate clarification before accepting the agreement.</p>
<h2>Review price, payment arrangements and other costs</h2>
<p>Identify the amount payable, when payment is due and what stages or conditions are associated with it. Some agreements describe fixed prices, while others use an hourly rate, recurring charge or another arrangement. Read any provisions dealing with additional expenses, changes to the agreed scope or circumstances that affect the payment.</p>
<p>For example, a fictional design project could have an agreed fixed fee with an initial payment and a later payment linked to delivery. The written terms should explain when each amount becomes payable and how a request for additional work is handled. Whether a particular provision is valid or enforceable depends on the applicable law and the agreement.</p>
<h2>Check deadlines and responsibilities</h2>
<p>Review the start date, duration, delivery milestones and other relevant dates. Determine whether the agreement explains how delay or a failure to supply necessary information will be addressed. If work involves several parties or stages, understand what must happen before the next part can proceed.</p>
<p>Also review responsibilities that are not directly related to delivery. These may involve providing information, protecting confidential material or communicating about changes. A reference to a responsibility should be understood in the context of the agreement, rather than treated as an isolated phrase.</p>
<h2>Read terms concerning changes and completion</h2>
<p>Some agreements provide a process for modifying the scope, replacing services or extending the duration. Identify how a change is requested, who can agree to it and whether it affects the price or schedule. Retain relevant written records of changes and communications.</p>
<p>Look at how the arrangement ends. This might involve completion of agreed work, a fixed end date, renewal, or a specified process for ending the arrangement earlier. Understand notice periods, outstanding obligations and what happens to materials or access when the arrangement ends. Do not assume that all agreements offer the same cancellation options.</p>
<h2>Consider provisions relating to disputes and governing law</h2>
<p>Agreements sometimes describe procedures for raising problems or resolving disputes. They may refer to a particular jurisdiction, court, arbitration arrangement or other process. The meaning and consequences of such provisions depend on the law that applies and the circumstances of the contract.</p>
<p>For important agreements, obtain advice from a qualified legal professional in the relevant jurisdiction if terms are unclear or you are concerned about their effect. Do not rely on a generic form or internet explanation to establish your rights, responsibilities or the enforceability of a particular provision.</p>
<h2>Maintain complete and accurate records</h2>
<ul><li>Check the identity and role of each party.</li><li>Review the relevant agreement, schedules and referenced documents together.</li><li>Record important dates, deliverables, payment terms and responsibilities.</li><li>Keep a copy of the version that was accepted and any later agreed changes.</li><li>Ask for clarification or appropriate professional advice about unclear provisions.</li></ul>
<p>The <a href="https://www.law.cornell.edu/wex/contract">Cornell Legal Information Institute's introduction to contracts</a> explains foundational concepts in US law. Requirements and remedies can vary significantly across jurisdictions and types of agreement. This article is a general guide to reading contractual information, not legal advice about a particular document. A careful review helps bring important questions into view, while qualified local advice is necessary when a decision depends on the legal meaning or consequences of a contract.</p>
$article$);

-- Update only existing standalone articles, never video-linked records.
DO $guard$
BEGIN
    IF (SELECT count(*) FROM editorial_patch) <> 5 THEN
        RAISE EXCEPTION 'Unexpected patch size';
    END IF;
    IF EXISTS (
        SELECT 1 FROM editorial_patch p
        LEFT JOIN public.articles a ON a.slug=p.slug
        WHERE a.slug IS NULL
    ) THEN
        RAISE EXCEPTION 'Expected article slug is missing; no update applied';
    END IF;
    IF EXISTS (
        SELECT 1 FROM editorial_patch p
        JOIN public.videos v ON v.slug=p.slug
          OR coalesce(to_jsonb(v)->>'article_slug','')=p.slug
          OR EXISTS (
              SELECT 1 FROM unnest(string_to_array(coalesce(to_jsonb(v)->>'aliases',''),',')) AS alias(value)
              WHERE btrim(alias.value)=p.slug
          )
    ) THEN
        RAISE EXCEPTION 'Video-linked slug detected; no update applied';
    END IF;
END;
$guard$;

SELECT a.slug,
       cardinality(regexp_split_to_array(btrim(regexp_replace(a.body_html,'<[^>]*>',' ','g')),'[[:space:]]+')) AS old_words,
       cardinality(regexp_split_to_array(btrim(regexp_replace(p.body_html,'<[^>]*>',' ','g')),'[[:space:]]+')) AS new_words
FROM public.articles a JOIN editorial_patch p USING (slug)
ORDER BY a.slug;
'@

if (-not $Apply) {
    $sql += "`nROLLBACK;"
    $sql | & docker compose exec -T db psql -X -U app -d app -v ON_ERROR_STOP=1
    if ($LASTEXITCODE -ne 0) { throw 'Preview failed. No content was changed.' }
    Write-Host 'Preview complete. No permanent changes made. Use -Apply only after checking these five slugs.'
    return
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupName = "articles-before-batch05-$stamp.dump"
$backupPath = Join-Path (Get-Location).Path $backupName
if (Test-Path -LiteralPath $backupPath) { throw 'Backup already exists; stop.' }
$containerBackup = "/tmp/$backupName"
& docker compose exec -T db pg_dump -U app -d app -Fc -t public.articles -f $containerBackup
if ($LASTEXITCODE -ne 0) { throw 'Database backup failed; no article update attempted.' }
& docker compose exec -T db pg_restore -l $containerBackup | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Database backup archive validation failed; no update attempted.' }
& docker compose cp "db:${containerBackup}" $backupPath
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $backupPath) -or (Get-Item -LiteralPath $backupPath).Length -eq 0) {
    throw 'Could not verify local backup; no article update attempted.'
}
Write-Host "Article-table backup: $backupPath"

$sql += @'

-- Only this column is updated. Existing IDs, dates, titles, descriptions, URLs,
-- video records, logs and configuration remain unchanged.
UPDATE public.articles AS a
SET body_html = p.body_html
FROM editorial_patch AS p
WHERE a.slug=p.slug AND a.body_html IS DISTINCT FROM p.body_html;

SELECT a.slug,
       cardinality(regexp_split_to_array(btrim(regexp_replace(a.body_html,'<[^>]*>',' ','g')),'[[:space:]]+')) AS saved_words
FROM public.articles a JOIN editorial_patch p USING (slug)
ORDER BY a.slug;

COMMIT;
'@

$sql | & docker compose exec -T db psql -X -U app -d app -v ON_ERROR_STOP=1
if ($LASTEXITCODE -ne 0) { throw 'Article update failed. Inspect the output; backup retained.' }
Write-Host 'Done. Only body_html was updated for five checked article records. No container restart required.'
