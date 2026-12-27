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

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-start-freelancing-online', $article$
<p>Freelancing means providing a service to clients as an independent worker rather than being employed by a single organization for all your work. Online freelancing can involve writing, design, website development, editing, administrative support or other skills that can be delivered remotely. Starting is less about joining every available platform and more about developing a service that a particular type of client understands and needs.</p>
<h2>Choose a service you can actually deliver</h2>
<p>Begin by listing tasks you can perform reliably. If you know how to create a basic website, for example, consider offering a small business landing page instead of promising to build every kind of web application. A clear service helps clients decide whether you are relevant and helps you estimate the time and materials required for a project.</p>
<p>Describe what the client receives in ordinary language. An offer such as "edit and proofread a business article of up to 1,000 words" communicates much more than "professional digital solutions." As you develop experience, you can expand the range of services that you are able to deliver.</p>
<h2>Build a portfolio before looking for clients</h2>
<p>You do not need previous paid work to create meaningful examples of your abilities. A beginner designer can prepare a sample brochure for a fictional business. A writer can create a well-researched sample article for a topic that their intended clients are likely to publish. A developer can demonstrate a small working project.</p>
<p>For each example, explain the problem you aimed to solve, the choices you made and the finished result. Clearly identify examples as personal projects or demonstrations when they were not commissioned by a client. Obtain permission before sharing confidential or client-owned material.</p>
<h2>Understand what a project requires before quoting</h2>
<p>Ask prospective clients about their goal, intended audience, existing materials and desired completion date. Clarify the number of deliverables, the format in which they are needed and the person responsible for reviewing them. A vague request for a website redesign could mean changing a single page or rebuilding an entire site, so these questions matter.</p>
<p>Estimate how long the actual work, communication, research and revisions will take. Compare this estimate with your availability. When deciding your fee, consider the scope, your level of experience and the cost of tools you need. Avoid promising work at a price or deadline that depends on everything going perfectly.</p>
<h2>Find suitable clients rather than contacting everyone</h2>
<p>Freelance marketplaces are one possible starting point. Professional networks, local businesses and recommendations from people you know are other approaches. Choose a channel where your intended audience is already active and where you can communicate respectfully.</p>
<p>When introducing yourself, briefly explain what you do and why it may be relevant to that business. For example, a website writer could mention a particular service page that would benefit from clearer explanations and link to a related writing sample. Do not claim to have reviewed a business unless you actually have. A thoughtful introduction is more informative than sending identical unsolicited messages to a large list of unrelated companies.</p>
<h2>Agree on the working arrangement in advance</h2>
<p>Document the requested deliverables, fee, payment schedule, expected review process and target completion date before beginning. Make it clear how additional requests or substantial changes will be handled. Both sides should know which files or permissions are necessary and when they need to be supplied.</p>
<p>Keep copies of the agreed scope and important communications. For work involving personal, confidential or licensed material, understand what you are permitted to use and share. If a project requires an agreement you do not understand, obtain appropriate professional guidance rather than assuming every clause is routine.</p>
<h2>Deliver a small first project professionally</h2>
<p>A manageable first assignment gives you an opportunity to practice the full process. Confirm the task, create a simple work plan and provide an update if a significant question or delay arises. Check the finished work against the original requirements before sending it to the client.</p>
<p>For example, a freelance editor might first read the brief, edit a document, verify that the requested formatting is preserved and provide the reviewed file with a short note about any unresolved questions. A clear handover reduces confusion and gives the client a useful record of what has been completed.</p>
<h2>Create a repeatable system for ongoing work</h2>
<ul><li>Keep a calendar of confirmed deadlines and scheduled client discussions.</li><li>Track project status, such as awaiting information, in progress, under review or completed.</li><li>Keep a separate record of invoices and received payments.</li><li>Review your workload before accepting new assignments.</li><li>Ask for specific feedback on the completed deliverable when appropriate.</li></ul>
<p>Once you have handled several projects, review which work suited your abilities, which tasks took longer than expected and where communication could improve. Use that experience to refine your service descriptions and estimates. Repeat business often depends on reliable delivery and clear expectations rather than an impressive list of unrelated skills.</p>
<h2>A realistic way to begin</h2>
<p>During your first week, choose a service and prepare a sample. In the following week, write a clear description of the service and identify a small group of relevant prospects. Set aside time for learning and testing your process even when no project is confirmed. Starting with a narrow, manageable offer allows you to improve your work without taking on responsibilities you cannot confidently fulfill.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('benefits-of-reading-books', $article$
<p>Reading a book gives you time to explore an idea, experience a story or learn a subject at your own pace. Unlike a short message or isolated headline, a longer text provides room for examples, context and different perspectives. The value of reading depends on what you choose, how you engage with it and the role it plays in your everyday life.</p>
<h2>Reading helps you explore unfamiliar ideas</h2>
<p>A well-written book can introduce a subject gradually, defining important concepts before examining more complicated questions. Someone interested in gardening, for example, can learn why plants need different growing conditions, how soil characteristics affect them and how to observe seasonal changes. A collection of short tips may be convenient, but a book can show how the individual ideas fit together.</p>
<p>The same applies to history, biography, science and other subjects. Look for books that explain their evidence, distinguish fact from interpretation and acknowledge uncertainty where it matters. Reading from more than one perspective can help you recognize where authors disagree and why.</p>
<h2>Stories make room for different perspectives</h2>
<p>Fiction can invite you to imagine situations beyond your own experiences. Characters may interpret the same event differently, make mistakes or struggle with decisions that have no simple solution. A story can encourage reflection because it allows these differences to unfold over time rather than describing them in a few sentences.</p>
<p>You do not have to agree with every character or author to find a story worthwhile. Ask what motivates a character, what information they lack and how the setting shapes their choices. These questions can make reading more engaging without turning every novel into an assignment.</p>
<h2>Developing a richer understanding of language</h2>
<p>Books expose readers to vocabulary, sentence structures and styles of expression in context. A new word may become easier to understand when you encounter it in a conversation between characters or as part of an explanation. Notice how an author introduces a topic, connects paragraphs and uses examples to make an idea clear.</p>
<p>If you are reading in a language you are learning, choose material that is challenging but still understandable. You do not need to stop at every unfamiliar word. Try following the meaning of the passage first, and look up a word when it prevents you from understanding an important point or appears repeatedly.</p>
<h2>Reading creates an opportunity for focused attention</h2>
<p>Longer texts can provide an activity that does not require constantly switching between unrelated topics. Choose a quiet reading period and keep unnecessary interruptions away when possible. For some people this may mean reading a printed book; for others, a dedicated reader or an electronic book with notifications turned off is more convenient.</p>
<p>Do not measure the quality of a reading session solely by the number of pages you finish. Some books are easy to read quickly, while technical or reflective works may take longer. Pausing to consider an example, re-reading a passage or taking a note can be valuable even if the session ends after only a few pages.</p>
<h2>Choose books according to what you want to gain</h2>
<ul><li><strong>For enjoyment:</strong> Explore fiction, humor, adventure or any genre that holds your interest.</li><li><strong>For practical learning:</strong> Choose guides that include explanations, workable examples and exercises.</li><li><strong>For understanding other experiences:</strong> Consider biographies, memoirs and carefully researched accounts.</li><li><strong>For discussion:</strong> Pick a book that raises questions or offers material you would like to consider with others.</li></ul>
<p>A book does not have to be famous or difficult to be useful. A clear guide that addresses a real question may be more valuable to you at a particular time than a widely recommended title in which you have little interest.</p>
<h2>Make reading a manageable habit</h2>
<p>Begin with a short reading period that fits your schedule, such as a few pages during a regular break. Keep the book in a place where you can easily reach it. If you often forget where you left off, use a bookmark or the progress feature in your reading application. The goal is to reduce the effort required to begin.</p>
<p>Consider borrowing books from a library, asking friends for recommendations or using sample chapters before choosing a book. Finish a book when you want to, but allow yourself to stop when it does not meet your needs. Turning a leisure activity into a rigid requirement can make it less enjoyable.</p>
<h2>Use notes to remember what matters to you</h2>
<p>If a book contains an idea you want to retain, write it in your own words. Include the page number or chapter when you might want to return to the original discussion. For a practical book, note one small action you would like to try rather than copying several pages of advice.</p>
<p>After finishing a novel, you might write a few sentences about a memorable character or an unexpected decision. After finishing a nonfiction book, list the main argument, an example that supported it and a question you still have. These simple notes can make later discussions more meaningful.</p>
<h2>Find a reading routine that suits your life</h2>
<p>The benefits of reading are not reserved for people who finish a certain number of books every month. Some readers enjoy one long novel over several weeks; others explore short guides on changing interests. Select material that offers enjoyment, knowledge or reflection, and choose a pace that leaves room for the rest of your responsibilities. A reading habit becomes more sustainable when it serves a genuine purpose rather than an arbitrary target.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-improve-productivity-at-home', $article$
<p>Working from home can offer flexibility, but it also puts work, household responsibilities and personal time in the same environment. A productive routine needs to help you complete useful work without making every hour of the day feel available for work. The goal is to make tasks easier to start, communicate clearly with colleagues and protect time for activities outside your job.</p>
<h2>Create a practical workspace</h2>
<p>You do not need a separate office to work effectively. Start by choosing a location with enough space for your most frequently used equipment, a comfortable seat and suitable lighting. Keep the materials for current tasks nearby, while storing unrelated paperwork and spare equipment elsewhere when possible.</p>
<p>If the workspace is shared with other family members, agree on when it will be needed and when calls are likely to occur. A simple arrangement, such as using headphones for meetings and clearing the desk after the workday, can make a shared area easier for everyone to use.</p>
<h2>Set a clear beginning and end to the workday</h2>
<p>Choose a routine that signals when work is starting. It might involve opening your calendar, checking messages that need urgent attention and selecting the most important task for the first work period. Avoid spending the entire start of the day reorganizing documents or reading unrelated updates.</p>
<p>Use a similar routine at the end of the day. Record completed tasks, note anything awaiting a response and choose the first useful action for tomorrow. Close work applications when your commitments allow. A short handover note to yourself reduces the temptation to continue checking work late into the evening simply because the computer is nearby.</p>
<h2>Plan work around the nature of your tasks</h2>
<p>Not every task requires the same environment. Writing a report or reviewing a complex document may benefit from an uninterrupted period. Routine email responses, scheduling and simple administrative work can often be grouped into shorter sessions. Plan important calls and deadlines in advance, then reserve suitable time for tasks that need concentration.</p>
<p>For instance, a designer working from home might use an uninterrupted morning session for a first layout, review feedback just before lunch and make revisions during the afternoon. Someone whose role requires responding to customers may need to organize focused work into smaller intervals. The schedule should reflect the responsibilities of the actual job rather than copying someone else's routine.</p>
<h2>Reduce unnecessary distractions</h2>
<p>Identify the interruptions that repeatedly take time away from your work. These might include unrelated browser tabs, frequent notification sounds, looking for missing files or switching between tasks without a clear reason. Change one source of distraction at a time and observe whether the new arrangement helps.</p>
<p>Keep an accessible note for tasks that come to mind while you are concentrating. If you remember that a document needs to be sent later, write it down and return to the task at hand. Some interruptions are important and require a response, but a written reminder can help you avoid turning every passing thought into a new task.</p>
<h2>Keep remote communication predictable</h2>
<p>When colleagues cannot see what you are working on, a clear update can prevent confusion. Use the communication channel your team has agreed to, and state what is complete, what remains and whether you need information from anyone. For a project with several contributors, clarify who is responsible for the next action.</p>
<p>Before a meeting, review the purpose and prepare questions or materials that will be needed. Afterward, summarize agreed actions and deadlines. A meeting that produces clear next steps is more useful than a long discussion that leaves people with different understandings of what was decided.</p>
<h2>Manage changes to the plan</h2>
<p>Home responsibilities, technical problems and new requests can disrupt even a well-planned day. Leave some space between important commitments when possible. If an unexpected task must be completed immediately, decide which planned activity can be moved and communicate changes that affect others.</p>
<p>When an interruption takes you away from a complex task, make a note about the current state. For example, if you are reviewing a report, write which sections are finished and which item you need to check next. Returning to this note can save time and reduce repeated work.</p>
<h2>Include breaks and personal time</h2>
<p>A work routine should allow appropriate breaks rather than treating them as unfinished work. Step away from your screen when you can, enjoy ordinary meals and make time for personal responsibilities. The structure of breaks depends on your role and circumstances, so choose an arrangement that fits your work rather than assuming one fixed schedule is suitable for everyone.</p>
<h2>Review the system at the end of each week</h2>
<ul><li>Identify the important work that was completed and any commitments that remain.</li><li>Notice which interruptions or missing resources caused repeated delays.</li><li>Check whether responsibilities and response expectations were clear to colleagues.</li><li>Choose one improvement for the following week, such as moving recurring administrative work into a single session.</li></ul>
<p>Productive home working is not about maximizing the number of hours spent in front of a computer. A useful routine helps you complete agreed work, respond to changes and maintain a clear division between work and the rest of the day. Build a system around the needs of your role and living environment, and adjust it gradually as those needs change.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-start-a-small-online-store', $article$
<p>An online store allows customers to discover products, review their details and place an order without visiting a physical shop. Starting a small store does not require a complicated catalog or an expensive custom website. It requires a clear product offering, a reliable process for completing orders and enough information for customers to understand what they are buying.</p>
<h2>Start with a manageable product selection</h2>
<p>Choose a group of products that you can describe accurately and deliver consistently. If you plan to sell handmade notebooks, for example, begin with a few sizes and designs rather than offering a large number of combinations. A smaller catalog makes it easier to test product photographs, packaging and the ordering process.</p>
<p>Consider who the product is intended for, what problem or interest it addresses and why a customer might choose it. Look at the questions potential customers ask. Their concerns may involve size, materials, delivery or compatibility rather than only price. Use those questions to improve your product information.</p>
<h2>Work out the order process before building the website</h2>
<p>Imagine an order arriving tomorrow. Determine how stock will be checked, how the product will be prepared, who will package it and how it will reach the customer. Understand the information you need at each stage, such as product selection, contact details and delivery address.</p>
<p>Write down the cost components associated with an order, including the product, packaging, payment processing and delivery when applicable. Keep track of these items and compare them with your proposed selling price. This is a planning exercise, not a guarantee of profitability; actual costs can change as the business operates.</p>
<h2>Choose how to build and manage the store</h2>
<p>A hosted store platform can provide a ready-made catalog, shopping cart and administrative interface. A content management system with an ecommerce feature may be useful if you need a content-focused website alongside the store. A custom website offers more control but normally requires more development and maintenance.</p>
<p>Compare options based on the number of products you need to manage, available payment and delivery features, the effort required to update content and the ability to export your records. Consider ongoing subscription or maintenance costs in addition to the initial setup.</p>
<h2>Create product pages that answer genuine questions</h2>
<p>Each page should identify the product clearly and provide useful photographs, an accurate description, available options and relevant dimensions or materials. When a product is provided in different colors or sizes, make it easy to understand which option is selected. Use your own images or images you have permission to publish.</p>
<p>For example, a notebook product page could include its cover material, paper size, number of pages and binding type. A photograph showing the notebook next to a familiar object can communicate its scale. Mention important limitations or care instructions instead of leaving customers to discover them after delivery.</p>
<h2>Make the purchase and support process understandable</h2>
<p>Show the price and relevant delivery costs clearly before an order is confirmed. Ask for only the information required for the purchase and provide an understandable order confirmation. Set out how customers can contact the business about incorrect or damaged items, delivery questions and other concerns.</p>
<p>Check the requirements that apply to your particular location, product category and business arrangement. Local rules can affect the information a shop must display and how it handles orders and customer data. If these requirements are unfamiliar, seek appropriate local professional guidance before launch rather than relying on another store's policies.</p>
<h2>Complete a test order before accepting real orders</h2>
<p>Walk through the store from a customer's perspective. Open a product page, select an available option, add it to the cart and review the order summary. Use an authorized test payment environment if your payment provider offers one. Confirm that the correct order details reach the person responsible for packing and dispatch.</p>
<ul><li>Test the website on a phone and a computer.</li><li>Check product options, prices and stock information.</li><li>Verify that important links and customer contact details are correct.</li><li>Review confirmation messages for accuracy.</li><li>Confirm that your team knows how to handle an order that needs attention.</li></ul>
<h2>Introduce the store to relevant customers</h2>
<p>Begin with the channels that make sense for your products. A craft business may already have a community of people who follow its work. A specialist supplier may benefit from useful explanations of product differences and compatibility. Publish content that genuinely helps potential customers choose, rather than repeatedly posting generic promotional messages in unrelated places.</p>
<p>Track the questions customers ask, whether they can find the right product and where they encounter difficulties. Early feedback may reveal a missing measurement, confusing delivery information or an unclear checkout step. Fixing those issues can be more useful than immediately adding new products.</p>
<h2>Keep the first version simple</h2>
<p>Review stock, product details and incoming orders regularly. Decide how much work you can realistically handle, and avoid expanding the catalog before you can complete existing orders reliably. A small online store grows through clear information, dependable processes and useful customer feedback. Treat the initial launch as a chance to learn which products and processes work in practice, then improve them in a measured way.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-care-for-houseplants', $article$
<p>Houseplants can bring greenery into indoor spaces, but different plants respond to very different growing conditions. A plant that thrives close to a sunny window may struggle in a dim corner, while a plant adapted to shade may not appreciate strong direct sunlight. Learning to observe your plant and choose a suitable environment is more useful than following one schedule for every species.</p>
<h2>Identify the plant and its basic needs</h2>
<p>Start by learning the name of the plant, using the label supplied by the seller whenever possible. A nursery may also be able to help identify a plant you received without a label. Understanding the species or variety gives you a better idea of its preferred light, temperature, moisture and soil conditions.</p>
<p>Consider the space where it will live. A bright living room and a windowless hallway offer very different conditions. Some species tolerate a range of environments, while others need particular conditions to remain healthy. If you share a home with children or animals, check whether the species is appropriate for that household before selecting it.</p>
<h2>Understand the light available in each room</h2>
<p>Observe the windows and where sunlight falls during the day. A location that appears bright at midday may have little light in the morning or evening. Nearby buildings, curtains and the season can all change the amount of light reaching a plant. Choose a position based on the plant's requirements rather than simply finding an empty area.</p>
<p>Some plants develop longer, weaker growth when they receive insufficient light. Others may develop damaged leaves if moved suddenly into conditions that are too bright for them. If you need to change a plant's position, consider doing so gradually and observe the appearance of new growth. Older leaves do not always recover even after conditions improve.</p>
<h2>Water based on conditions, not just the calendar</h2>
<p>The amount of water a plant needs depends on its species, pot size, soil, temperature and growing conditions. A small pot near a warm window may dry at a different rate from a large pot in a cooler room. Before watering, check the condition of the growing medium in a way appropriate for the plant.</p>
<p>Use a pot with suitable drainage for species that need water to pass through their growing medium. Do not leave a plant standing in accumulated water unless it is a species that requires such conditions. Emptying an ordinary drainage tray after excess water has collected can help prevent the medium remaining wet for longer than intended.</p>
<h2>Choose an appropriate pot and growing medium</h2>
<p>Pots and growing media influence how much air and moisture reach the roots. A suitable mixture for a cactus may dry more quickly than one intended for plants that prefer consistent moisture. Read labels when purchasing potting materials and select a mixture suited to the species you are growing.</p>
<p>A larger pot is not always better. Moving a small plant into a very large container changes how much growing medium surrounds its roots and how quickly moisture leaves the container. When repotting is necessary, choose an appropriate container and handle the roots gently. Avoid repeatedly repotting a plant merely because its leaves have changed.</p>
<h2>Observe new growth and changes over time</h2>
<p>Leaf color, growth rate and the appearance of the growing medium can offer clues about a plant's condition. However, the same visible change can have more than one cause. Yellowing leaves, for example, might relate to water, light, normal leaf aging or something else. Consider recent changes in the plant's environment before choosing a response.</p>
<p>Inspect both surfaces of leaves and the stems occasionally. If you notice insects, unusual webbing or recurring damage, identify the problem before using a treatment. Keeping an affected plant apart from nearby plants while you investigate can make observation easier. Follow the instructions of any product specifically selected for the plant and identified problem.</p>
<h2>Adapt your care as seasons and conditions change</h2>
<p>Indoor temperatures, daylight and heating or cooling practices may change throughout the year. As a result, a watering routine that worked during a warm, bright period might no longer be appropriate in a cooler or darker period. Pay attention to how quickly the growing medium dries and whether the plant is actively producing new leaves.</p>
<p>If you use fertilizer, choose a product suitable for the plant and follow its directions. Adding more than recommended does not replace suitable light or watering. When a plant is struggling, review the basic conditions rather than immediately applying several treatments at once.</p>
<h2>Create a simple plant care record</h2>
<ul><li>Record the plant's name and the location where it is growing.</li><li>Note when it is watered or moved to a different position.</li><li>Write down changes in growth or leaf appearance.</li><li>Review any plant-specific care instructions before changing the routine.</li></ul>
<p>This record does not need to be complicated. A few observations can help you understand how a particular species responds to your home. If you have several plants, keep their requirements separate instead of assuming they should all receive identical care. The most useful starting point is an environment suited to each species, a thoughtful watering routine and regular observation of new growth.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-learn-a-new-language', $article$
<p>Learning a new language opens up opportunities to communicate with more people, understand different communities and explore books, films and everyday conversations in another language. The process takes practice, but you do not need to master every grammar rule or memorize a large dictionary before beginning to use what you know.</p>
<h2>Choose a clear reason for learning</h2>
<p>Decide where you would like to use the language. Someone preparing for a short visit may want to understand greetings, directions and common shopping questions. A person who needs the language at work may focus on introductions, scheduling and professional vocabulary. A reader interested in literature may eventually need more advanced reading skills.</p>
<p>Write a small goal you can test in everyday practice. For example, you might aim to introduce yourself, explain where you live and ask another person a few simple questions. This goal provides a useful direction for choosing which vocabulary and expressions to study first.</p>
<h2>Learn words as part of useful expressions</h2>
<p>Vocabulary becomes easier to use when you understand the situation in which it appears. Instead of memorizing a long list of unrelated words, learn expressions connected to common activities. Practice phrases for asking a question, making a request, expressing an uncertainty or describing what you did.</p>
<p>Change a familiar phrase to create another meaningful sentence. If you learn how to ask whether a particular item is available, practice replacing that item with other nouns you know. This approach allows a small collection of expressions to become useful in many situations rather than limiting you to an exact memorized example.</p>
<h2>Make listening a regular part of study</h2>
<p>Choose audio material that is appropriate for your current level. A short dialogue with a transcript may be more useful to a beginner than a long conversation that is almost impossible to follow. Listen to understand the overall situation first, then examine expressions that seem important or appear several times.</p>
<p>Try listening again after reading the transcript. Notice how words sound when they appear in connected speech. Different speakers may have different accents or speaking styles, so avoid assuming that a single recording represents every way a language is spoken. Listening to varied suitable examples can gradually make the sounds more familiar.</p>
<h2>Practice speaking before you feel completely ready</h2>
<p>Begin with short responses and questions you can understand. Practice introducing yourself, describing an ordinary activity or asking for clarification. If you do not know a word, try explaining the idea with language you already know. The ability to communicate a simple idea is useful even when the sentence is not perfect.</p>
<p>A conversation partner, teacher or language exchange may provide feedback on expressions that are unclear. Ask for corrections on a small number of important points rather than attempting to fix every mistake at once. After a conversation, record the expressions you wanted to use but could not remember, and practice them before the next conversation.</p>
<h2>Study grammar through meaningful examples</h2>
<p>Grammar helps explain how the parts of a sentence relate to one another. Begin with structures that allow you to express common meanings, such as asking a question, describing an action and making a negative statement. Use sample sentences to understand the pattern, then produce examples that relate to your own life.</p>
<p>Languages organize meaning differently, so a direct word-for-word translation from your first language may not always produce a natural expression. When you encounter a surprising structure, compare several examples before drawing conclusions. A reliable course, reference book or teacher can help explain patterns that are difficult to understand independently.</p>
<h2>Read and write at an appropriate level</h2>
<p>Short messages, beginner stories and simple descriptions provide manageable reading practice. Try understanding the main idea before looking up unfamiliar words. If almost every sentence requires a dictionary, choose an easier text or use a version with helpful explanations.</p>
<p>For writing practice, prepare a brief description of your day, a message arranging a meeting or a short account of a recent event. Read it afterward and check whether the intended meaning is clear. Save examples of your own writing so you can compare earlier and later attempts at similar tasks.</p>
<h2>Create a practice routine you can maintain</h2>
<ul><li>Review a few expressions from a previous session.</li><li>Learn one small group of related words or a sentence pattern.</li><li>Use the new material in a short conversation, listening activity or written example.</li><li>End by noting a question or expression to revisit next time.</li></ul>
<p>On days when you have limited time, a short review may be enough. On quieter days, use an extended practice period to read, listen or participate in a conversation. Regular contact with the language is more manageable than a demanding schedule that cannot fit your responsibilities.</p>
<h2>Measure progress using real abilities</h2>
<p>Check whether you can complete the goal you set at the beginning. Can you introduce yourself more naturally, understand the purpose of a simple conversation or write a clear message? Choose the next goal based on the situations you would like to handle. Learning a language is a continuing process, and the most rewarding improvements often appear when you discover that you can do something that previously seemed difficult. Keep choosing useful material, asking questions and finding opportunities to communicate at your current level.</p>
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
$backupName = "articles-before-batch02-$stamp.dump"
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
