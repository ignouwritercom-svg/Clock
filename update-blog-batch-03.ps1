# Blog-only body_html updates. Windows PowerShell 5.1 / PowerShell 7.
# Run from the existing Docker Compose project directory.
# Default = preview only. -Apply = backup, then transactionally update six articles.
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

INSERT INTO editorial_patch (slug, body_html) VALUES ('smart-grocery-shopping-tips', $article$
<p>Grocery shopping becomes easier when you know what your household needs, what is already available at home and how you plan to use new purchases. A useful shopping routine can reduce forgotten ingredients, duplicate purchases and food that goes unused. It is possible to make more thoughtful buying decisions without treating every trip as a search for the lowest-priced item.</p>
<h2>Check what you already have before making a list</h2>
<p>Look through the refrigerator, freezer and cupboard before leaving home. Note ingredients that are available in useful quantities and any items that need to be used soon, following the storage guidance and dates on their packaging. This gives you a starting point for planning ordinary meals and reduces the chance of purchasing things that are already in the kitchen.</p>
<p>For example, if you have rice, canned beans and several vegetables, you may only need a few additional ingredients to complete a meal. If you find several unopened packets of the same pantry item, write down a reminder not to buy another one until you need it. A small inventory can make a weekly list more accurate.</p>
<h2>Plan around meals your household will actually prepare</h2>
<p>Consider the coming week's schedule. On evenings with limited preparation time, you might choose familiar meals with relatively few steps. On an available afternoon, you might prepare a meal that uses several fresh ingredients. Include the foods and quantities appropriate for the people eating at home.</p>
<p>Choose ingredients that can be used in more than one planned meal when that is practical. For instance, a vegetable that goes into a soup could also be served in another dish, provided it is stored and used appropriately. Planning overlapping ingredients can make it easier to finish a package before buying another.</p>
<h2>Organize the shopping list by store section</h2>
<p>Group products such as fresh produce, dairy, pantry ingredients, frozen foods and household supplies. This helps you work through the store without walking repeatedly between sections. Include any particular size or variety that matters so you can recognize suitable products when you arrive.</p>
<p>You can use a paper list, a notes app or a shared list that household members can update. The most useful method is one that remains accessible during the trip. Mark items as they are collected and keep a separate note for things that are not available, rather than immediately choosing a substitute that may not meet your needs.</p>
<h2>Compare unit prices rather than package prices alone</h2>
<p>Two packages of the same product may have different quantities. Comparing the price per kilogram, litre or other consistent unit makes their relative cost easier to understand. Check the quantity and ensure you are comparing products that serve the same purpose.</p>
<p>As a simple example, suppose a 500-gram packet costs 60 currency units and a one-kilogram packet costs 110. The first comes to 120 per kilogram and the second to 110 per kilogram. The larger packet has a lower unit price, but it is only a sensible purchase if your household will use the quantity and has suitable storage for it.</p>
<h2>Decide whether promotions are useful for you</h2>
<p>Multi-buy offers and temporary discounts can be helpful when they match something already on the list. Read the conditions carefully and check the total amount you would spend. A promotion on three packets is not necessarily a saving if you need only one and will not use the remaining items.</p>
<p>Consider alternatives too. A different package size, a suitable store brand or a product that is already available at home may work just as well. Compare ingredients, characteristics and any relevant preferences before substituting one product for another. The cheapest product is not automatically the best choice for every household.</p>
<h2>Make practical decisions about fresh and longer-lasting foods</h2>
<p>Different types of groceries serve different purposes. Fresh ingredients may be ideal for a meal you plan to make soon. Frozen or shelf-stable ingredients may be convenient for meals later in the week or when a shopping trip is delayed. Consider the preparation and storage requirements rather than treating one category as universally preferable.</p>
<p>When buying produce, observe its visible condition and choose quantities that fit your plan. Follow appropriate storage instructions once you return home. Organize items so you can see what is available, and review your planned meals if an ingredient needs to be used earlier than expected.</p>
<h2>Review the bill and improve your next trip</h2>
<ul><li>Check the receipt for the purchases you expected to make.</li><li>Note which planned meals were prepared and which ingredients were left unused.</li><li>Identify items you regularly run out of before the next trip.</li><li>Adjust package sizes or shopping frequency based on what your household actually uses.</li></ul>
<p>Grocery shopping is a recurring activity, so small observations can gradually improve the routine. A realistic list, an understanding of available ingredients and careful comparison of products make shopping more organized. The aim is to purchase suitable food and household supplies for your circumstances, not to follow a rigid set of rules that does not fit your family's needs.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-seo-basics', $article$
<p>Search engine optimization, usually shortened to SEO, is the practice of making a website easier for people and search engines to understand and discover through unpaid search results. For a small website, a sensible starting point is not an enormous list of technical tasks. It is a clear understanding of what the site offers, which questions its intended audience has and whether its important pages provide useful answers.</p>
<h2>Understand the purpose of each page</h2>
<p>Before researching keywords, identify what visitors should be able to accomplish on a particular page. The home page of a local repair service might introduce its business and link to the services available. A detailed service page could explain what a repair involves, the information required for an estimate and how to contact the business.</p>
<p>A blog article has a different role. Someone searching for an explanation of a common problem may want to understand its causes before deciding whether a service is necessary. Write the page for that purpose instead of turning every paragraph into an advertisement or copying the same information across many URLs.</p>
<h2>Use keyword research to understand search intent</h2>
<p>Keywords are the words and phrases people use when searching for information, services or products. Consider the questions customers ask, review relevant search results and group related phrases by the task the searcher is trying to accomplish. Some searches are primarily informational, while others suggest that a person is comparing options or looking for a business.</p>
<p>For example, "how to maintain a bicycle chain" asks for a practical explanation. "Bicycle repair service" suggests a different need. An article explaining maintenance and a service page explaining repair options can work together when both have a genuine purpose. Avoid creating separate near-identical pages for every variation of a phrase.</p>
<h2>Write clear titles, headings and descriptions</h2>
<p>Give each important page a descriptive title that reflects its contents. The main heading should help visitors recognize where they are, while subheadings can divide longer explanations into useful sections. Use relevant terms naturally when they are needed to explain a subject. Repeating the same keyword in every heading can make the text more difficult to read.</p>
<p>A concise page description can summarize what visitors will find. Think of it as an opportunity to explain the main benefit or answer rather than a place to list unrelated search terms. Search results may present a page differently depending on the query, so ensure that the actual page content also provides clear explanations.</p>
<h2>Connect related pages with useful internal links</h2>
<p>Internal links help readers move between relevant sections of a website. If a guide discusses how to choose a particular product and the website has a detailed comparison page, a link at the relevant point can save visitors time. Descriptive link labels communicate what someone can expect to find after opening the linked page.</p>
<p>Review navigation to ensure important pages are accessible from a logical part of the website. Avoid leaving meaningful pages accessible only through direct addresses that visitors are unlikely to discover. When a page becomes outdated, review whether it should be improved, combined with another page or handled appropriately through the site's existing content management process.</p>
<h2>Check the website's technical foundations</h2>
<p>Search visibility depends in part on whether pages can be accessed and understood. Check whether important URLs return the intended content, whether navigation works and whether the website is readable on mobile devices. Ensure that pages intended for public discovery are not accidentally restricted or blocked.</p>
<p>Review issues such as broken links, duplicate URLs, unnecessarily heavy images and confusing redirects. Use available webmaster tools to understand indexing and crawl issues, but interpret the reports in the context of your site. A reported issue may be intentional on a private or administrative page, so do not remove restrictions without understanding their purpose.</p>
<h2>Develop content that has a reason to exist</h2>
<p>Choose topics based on the information your audience genuinely needs. A small business might publish a guide explaining different service options, a maintenance checklist or answers to frequently asked questions. Include real examples and evidence when available, and avoid presenting invented customer results or unverifiable claims as facts.</p>
<p>Longer articles are useful when the topic requires explanation, but a simple question does not necessarily need thousands of words. Aim for complete, accurate information with a logical reading order. Review facts, examples and links before publishing, and update material when important information changes.</p>
<h2>Measure outcomes and make steady improvements</h2>
<ul><li>Review which pages receive impressions and visits from relevant queries.</li><li>Identify pages that may not be fulfilling the needs of their intended audience.</li><li>Check for technical problems that prevent access to useful content.</li><li>Record significant changes so you can compare results over time.</li><li>Look at meaningful outcomes such as relevant enquiries or use of informational resources.</li></ul>
<p>Organic search performance can change for many reasons, including competition, user demand and changes to search systems. A single page edit does not guarantee a particular ranking. For a small website, SEO is an ongoing process of improving useful content, maintaining accessible pages and evaluating whether visitors can find and accomplish the tasks that matter to them.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('basics-of-home-networking', $article$
<p>A home network connects devices so they can communicate with one another and, in most households, access the internet. Phones, computers, televisions and printers may use the same network even when they have different purposes. Understanding the basic parts of a home network helps you describe problems more accurately and make informed decisions about equipment and connections.</p>
<h2>Distinguish the modem, router and access point</h2>
<p>A modem or an equivalent connection device provides a link between a household and its internet service provider's network. The exact equipment depends on the type of internet connection; fiber connections, for example, may use an optical network terminal. A router connects different networks and directs traffic between them, including traffic moving between the home network and internet connection.</p>
<p>A wireless access point allows compatible devices to connect using WiFi. Many home networking devices combine several functions in one unit, so a single box may serve as the router, wireless access point and switch. Understanding the functions is more important than assuming every household has a separate device for each.</p>
<h2>How devices receive network addresses</h2>
<p>Devices need addresses so network traffic can reach the intended destination. In a typical home network, a service called Dynamic Host Configuration Protocol, or DHCP, can automatically provide devices with local network settings. This is one reason a new phone or laptop can often join a home network without manually entering a full set of network details.</p>
<p>The router may maintain a list of connected devices and their assigned local addresses. These details can be useful when identifying which device is experiencing a problem. Local network addresses are not necessarily the same as the public address used when communicating over the internet.</p>
<h2>Compare wired and wireless connections</h2>
<p>A wired Ethernet connection uses a physical cable between compatible equipment. It can be practical for stationary devices such as a desktop or television located near a network port. WiFi provides a wireless connection, allowing mobile devices to connect without remaining attached to a cable.</p>
<p>Wireless performance varies with the environment. Distance, building materials, nearby networks and the capabilities of the equipment can all influence the connection. A wired connection can help distinguish a wireless coverage problem from a more general internet service problem, provided the test device and cable are suitable.</p>
<h2>Understand the role of a network switch</h2>
<p>A network switch creates additional Ethernet connections within a network. If a router has fewer Ethernet ports than the number of stationary devices you want to connect, a suitable switch can provide more ports. The switch connects to the existing network and allows compatible devices to communicate through it.</p>
<p>A switch is not a replacement for the router's connection to the internet, and adding more ports does not automatically increase the speed of the internet service plan. Select equipment according to the number and type of devices you need to connect and the capabilities of the existing network.</p>
<h2>Plan WiFi coverage around your home</h2>
<p>Consider where the network is used most often. The place where an internet cable enters the building may not be the best position for wireless coverage if the equipment is enclosed, distant from frequently used rooms or obstructed by walls. Observe how devices behave in different locations before deciding whether additional equipment is needed.</p>
<p>Some homes use multiple access points or a mesh system to extend wireless coverage. These arrangements vary in how the access points communicate with one another. A system connected by Ethernet may behave differently from a system that uses wireless connections between units. Check your equipment's capabilities and the options available in your home.</p>
<h2>Maintain the network and its settings</h2>
<p>Keep a record of the equipment you use and the provider or manufacturer responsible for supporting it. Network settings such as wireless names, connected devices and available updates are commonly managed through an administration interface or application. Avoid changing unfamiliar settings without understanding their effect, especially on a network used by other household members.</p>
<p>Review the equipment's guidance for supported WiFi protection, account access and updates. Set up access appropriately for people who need to use the network. When integrating a new device, consider whether it actually needs network access and whether its connection requirements match the equipment you already have.</p>
<h2>Follow a simple troubleshooting sequence</h2>
<ul><li>Identify whether the issue affects one device or several devices.</li><li>Check whether the device is connected to the expected network.</li><li>Compare performance in different locations or with a suitable wired connection.</li><li>Look for relevant status information from the router or internet provider.</li><li>Record when the issue occurs and which equipment is involved before seeking support.</li></ul>
<p>For example, if a laptop works normally near the router but has difficulty in a distant room, the wireless connection is a reasonable area to investigate. If several devices lose internet access at the same time, the problem may involve the router or the connection beyond it. These observations help narrow the issue without assuming the cause. A well-understood home network is easier to maintain because you know what each component does and can describe changes or problems clearly.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-cloud-storage', $article$
<p>Cloud storage allows files to be saved using a service that makes storage space available over a network. People often use it to access documents from several devices, share files with others or keep copies of selected information outside their own computer. Choosing a storage service begins with understanding how you want your files to behave and what features you need.</p>
<h2>Understand the difference between storage and synchronization</h2>
<p>A storage service holds files so that authorized users can retrieve them. A synchronization feature keeps selected files or folders consistent across devices or an online account. When a synchronized file changes on one device, the service may distribute the new version to other connected places.</p>
<p>This behavior is convenient for working on the same document from a computer and a tablet, but it may also synchronize an unwanted modification or deletion. Understand exactly how your service handles changes before relying on synchronization as your only method of keeping important files available.</p>
<h2>Think about the job you need storage to perform</h2>
<p>Someone who wants to share a few personal photographs has different requirements from a team collaborating on thousands of active documents. Begin by listing the categories of files you need to store, the approximate amount of space required and who should be able to access them.</p>
<p>Consider how often files change, whether large files must be uploaded regularly and whether you frequently need to work while offline. A service that makes documents convenient to access online may have different options for making them available locally. Compare these features with the tasks you actually perform rather than choosing the largest available storage plan by default.</p>
<h2>Compare storage plans using practical criteria</h2>
<ul><li><strong>Capacity:</strong> Determine how much data the plan can hold and whether additional space is available.</li><li><strong>Compatibility:</strong> Check which devices, browsers and operating systems the service supports.</li><li><strong>Sharing:</strong> Understand how individual files and folders can be shared.</li><li><strong>Recovery:</strong> Review the options for recovering deleted files or previous versions.</li><li><strong>Export:</strong> Consider how you would retrieve your files if you changed services.</li></ul>
<p>Two services with similar capacity can be very different in other respects. For example, one may provide features suited to individual photo collections while another focuses on collaboration. Write down the features that matter most to you and compare options using the same criteria.</p>
<h2>Organize folders before moving large collections</h2>
<p>Start with a small, clearly organized set of files. Create folders around activities or projects, such as household documents, an active work project or an archive. Give files descriptive names and avoid moving several unrelated collections into a single folder simply because the service has enough space.</p>
<p>If you are transferring an existing collection, decide whether you need to preserve its original folder structure or improve it first. Check that files have been uploaded as expected before removing any previous copy. For shared work documents, agree on the arrangement with other people who will need to locate them.</p>
<h2>Understand sharing and collaboration</h2>
<p>Cloud services may support sharing by inviting specific people, creating links or providing other forms of collaborative access. Review which options the service offers and choose an arrangement appropriate for the information. A link intended for a small project group should not automatically provide access to unrelated folders.</p>
<p>When a collaboration ends, review whether shared access is still required. Keep ownership and responsibility clear when important documents are stored by an organization. For example, a team should know who can retrieve a completed report if the person who originally organized the folder leaves the project.</p>
<h2>Check retention, recovery and data management features</h2>
<p>Services may handle deleted files, older document versions and account inactivity in different ways. Some offer a period during which a deleted file can be recovered, while the available options and limits depend on the particular service and plan. Check the relevant documentation before assuming a recovery feature will be available when needed.</p>
<p>Consider how the service handles access to the information and what settings are available for protecting it. Encryption and account access are distinct topics: a service may protect stored or transmitted data while still requiring you to manage who is authorized to open a file. Select storage according to the sensitivity and requirements of the information you intend to place there.</p>
<h2>Keep independent copies of important information</h2>
<p>Think about situations in which you might temporarily lose access to an online account, a connected device is lost or a file is changed accidentally. For important information, an independently maintained copy can provide another way to recover it. Test the process by confirming that selected files can be retrieved and opened from the copy when appropriate.</p>
<p>Do not assume that a folder on a second device is independent if it is synchronized with the same online account. Understand which changes are copied between the locations and how you would restore a file from an earlier state.</p>
<h2>Begin with a small trial</h2>
<p>Choose a few non-sensitive files and experiment with uploading, downloading, organizing and sharing them. Notice how changes are handled and whether the service works comfortably across your devices. Review your choices before transferring a larger collection. The best cloud storage option is one that fits your actual requirements, provides features you understand and allows you to manage your files reliably over time.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-build-a-budget-spreadsheet', $article$
<p>A budget spreadsheet is a simple way to record money coming in, expenses going out and the difference between planned and actual figures. It can help you understand how transactions fit together during a chosen period, such as a month. You do not need advanced spreadsheet skills to create a useful tracking document; a clear layout and a few basic formulas are enough to begin.</p>
<h2>Decide what the spreadsheet should record</h2>
<p>Start by choosing the period and type of information you want to review. A monthly spreadsheet might track personal or household income and expenses. A project spreadsheet may instead record a particular set of funds and purchases. Keep separate records when combining them would make the results confusing.</p>
<p>Choose one currency for each set of totals. If you record transactions in multiple currencies, keep the original currency visible and use an appropriate conversion method before combining figures. Otherwise, numbers that represent different currencies will be added together as though they were equivalent.</p>
<h2>Create a transaction table</h2>
<p>Open a blank sheet and create clearly labeled columns for Date, Description, Category, Income and Expense. A Note column can be helpful when a transaction needs additional context. Use date formatting for dates and a consistent numerical format for amounts. Enter positive numbers in the income or expense column according to the transaction type rather than placing the same amount in both columns.</p>
<p>For example, a salary or payment received can be entered in Income, while a utility bill can be entered in Expense. The description should make it possible to identify the transaction later without storing unnecessary sensitive information. A generic description such as "electricity bill" may be sufficient for a personal tracker.</p>
<h2>Define categories you can understand consistently</h2>
<p>Examples of expense categories include housing, utilities, groceries, transportation, communication and other household purchases. Choose groups that match the information you want to review. If a category contains a mixture of unrelated expenses, it may be difficult to learn anything useful from its total.</p>
<p>At the same time, avoid splitting every individual expense into a separate category. That creates unnecessary work and can make monthly comparison difficult. For a beginner spreadsheet, a manageable group of categories and consistent labels are more useful than a highly detailed system that is rarely updated.</p>
<h2>Calculate income, expenses and the difference</h2>
<p>Suppose the first transaction starts on row 2, Income is column D and Expense is column E. A simple total for income across rows 2 through 101 is <code>=SUM(D2:D101)</code>. The corresponding expense total is <code>=SUM(E2:E101)</code>. You can subtract the expense total from the income total to calculate the difference for that period.</p>
<p>Place the summary outside the transaction range so the formulas do not accidentally include their own result. If more transactions are added beyond row 101, extend the ranges or use a suitable spreadsheet table so the relevant new rows are included. Check the calculation with a few example numbers before entering a large collection of transactions.</p>
<h2>Include a simple budget-versus-actual summary</h2>
<p>In a separate sheet or section, list the categories and create columns for Planned Amount, Actual Amount and Difference. If planned expenses appear in column B and actual expenses in column C, the formula <code>=B2-C2</code> yields the difference for that category on row 2. Label it clearly so a positive or negative result has an understandable meaning.</p>
<p>As an illustrative calculation, if a grocery category was planned at 4,000 units and the entered actual expenses total 4,350 units, the difference is negative 350 units using this formula. This shows how the recorded figure compares with the plan. It does not by itself establish why the difference occurred or what decision should follow.</p>
<h2>Handle transfers and unusual transactions carefully</h2>
<p>Moving money between your own accounts is different from receiving new income or paying an outside expense. If you track multiple accounts together, recording a transfer as new income in one place and a new expense in another can distort some summaries. Decide how transfers will be recorded and label them consistently.</p>
<p>Refunds, reimbursements and periodic bills may also need a consistent treatment. Check whether the transaction affects the period you are reviewing and whether an earlier recorded expense needs an adjustment. Add a note when the reason for an unusual entry may be difficult to remember later.</p>
<h2>Make the spreadsheet easy to check</h2>
<ul><li>Use a consistent format for dates and monetary amounts.</li><li>Keep category names consistent, using a drop-down list if useful.</li><li>Check that formulas include the entire intended range.</li><li>Compare selected entries and totals against the records from which they were entered.</li><li>Maintain copies of important spreadsheets in an appropriate location.</li></ul>
<p>Use the spreadsheet regularly enough that it remains accurate. Review entries at a convenient interval, correct errors when you find them and compare recorded figures with the intended plan. A budget spreadsheet is a tool for organizing and understanding information. Its usefulness comes from clear categories, accurate records and calculations that you can verify, not from complicated charts or formulas that obscure the original transactions.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-save-electricity', $article$
<p>Reducing unnecessary electricity use begins with understanding which appliances and activities require energy in your home. You do not need to replace every appliance or make major changes to your property at once. A practical approach is to review routine habits, observe where electricity is being used and consider adjustments that fit the needs of your household.</p>
<h2>Understand what your electricity bill measures</h2>
<p>Electricity consumption is commonly recorded in kilowatt-hours, often written as kWh. A kilowatt-hour describes an amount of electrical energy. In a simplified example, a device drawing one kilowatt continuously for one hour uses one kilowatt-hour. The actual consumption of many appliances changes during operation, so this example illustrates the relationship rather than predicting every appliance's usage.</p>
<p>Review the consumption figures on your bill rather than considering only the final amount. The amount charged may include tariffs, fixed charges or other components that are different from energy consumption itself. Comparing similar periods can help you understand whether electricity use has changed, while also considering weather and changes in household activity.</p>
<h2>Use lighting according to the needs of each room</h2>
<p>Switch off lights in spaces that do not need them and use natural daylight where it is suitable. Consider efficient lamps when replacing existing lighting, checking brightness, fitting compatibility and the requirements of the location. A suitable lamp in a regularly used room may make more practical sense than replacing every lamp immediately.</p>
<p>When comparing lighting products, look at the information about brightness and energy consumption rather than assuming that different lamps with the same stated power produce identical light. Choose lighting that remains comfortable and adequate for tasks such as reading, cooking and moving around the home.</p>
<h2>Review the way rooms are heated or cooled</h2>
<p>Heating and cooling can involve substantial energy use in some homes, depending on the climate, equipment and building. Use the settings and schedules appropriate for your household's comfort and needs. Avoid leaving equipment operating in spaces that do not require it when the system and circumstances allow.</p>
<p>Observe where the home gains heat in hot weather or loses heat in cold weather. Curtains, suitable window coverings and managing doors between spaces can be useful in some situations. Keep normal ventilation requirements in mind and follow the manufacturer's instructions for heating and cooling equipment. If a building or appliance needs repair, seek suitable professional assistance rather than attempting unfamiliar modifications.</p>
<h2>Consider how appliances are used</h2>
<p>Think about the activities that take place repeatedly. For example, a household may use a washing machine several times a week, run computers for work or use a refrigerator continuously. Review the existing equipment's operating guidance and choose suitable settings for the task.</p>
<p>When using an appliance that offers several programs, understand the purpose of those programs. An energy-saving setting may differ in temperature, duration or another characteristic, and it may not be appropriate for every item. Follow the instructions for the equipment and materials being used, rather than changing settings without regard to the task.</p>
<h2>Identify equipment that remains on unnecessarily</h2>
<p>Some devices continue to use electricity while waiting for a command or maintaining a particular function. Review equipment that remains on when it is no longer needed. Switch off ordinary devices when it is appropriate and safe to do so, following their instructions.</p>
<p>Do not disconnect equipment that is required to remain powered, such as essential medical devices, safety equipment or systems that rely on continuous operation. If you use power strips or timers, select suitable products and follow their ratings and operating instructions. Do not attempt alterations to electrical wiring or connections without qualified help.</p>
<h2>Compare appliances when a replacement is needed</h2>
<p>If an appliance is reaching the end of its useful life, consider energy information when comparing replacements. Look at capacity, expected use, available energy labels and the requirements of the household. A device with useful efficiency features may still be unsuitable if its capacity or other characteristics do not meet your needs.</p>
<p>Compare the available information using the same measurement period and test conditions where possible. Operating costs depend on actual usage and local electricity prices. Do not assume that a product will pay for itself within a specific period unless the calculation is based on appropriate figures.</p>
<h2>Review changes with a simple record</h2>
<ul><li>Note the electricity consumption shown on each bill or available usage report.</li><li>Record significant changes in household occupancy, weather or appliance use.</li><li>Choose one or two practical adjustments and observe whether they fit your routine.</li><li>Review usage over a meaningful period and avoid attributing every change to a single action.</li></ul>
<p>If a household experiences an unexpected increase in electricity consumption, review recent changes and discuss unexplained problems with the service provider or an appropriate professional. Avoid unsafe experiments with meters or electrical equipment. Saving electricity is most effective when changes are practical, equipment operates as intended and the home remains comfortable and suitable for the people living in it. Start with everyday choices, review the results and make further changes where they offer a genuine benefit.</p>
$article$);

-- Update only existing standalone articles, never video-linked records.
DO $guard$
BEGIN
    IF (SELECT count(*) FROM editorial_patch) <> 6 THEN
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
    Write-Host 'Preview complete. No permanent changes made. Use -Apply only after checking these six slugs.'
    return
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupName = "articles-before-batch03-$stamp.dump"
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
Write-Host 'Done. Only body_html was updated for six checked article records. No container restart required.'
