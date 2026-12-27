# Blog-only body_html updates. Windows PowerShell 5.1 / PowerShell 7.
# Run from the existing Docker Compose project directory.
# Default = preview only. -Apply = backup, then transactionally update six articles.
[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker CLI not found in this PowerShell session.'
}

# Verify that the current Compose project has the running db service.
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

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-cloud-computing', $article$
<p>Imagine launching a website without buying a server, or opening your work files from a laptop and a phone without carrying a USB drive. Both are familiar examples of cloud computing. Instead of owning every computer and storage device needed for a task, people and organizations use computing resources provided over a network.</p>
<h2>How cloud computing works</h2>
<p>Cloud providers operate data centers containing servers, networking equipment and storage systems. Customers access these resources through websites, applications, dashboards or programming interfaces. A small business might rent a virtual server, while an individual might simply open an online document editor. The underlying infrastructure is different from the interface the customer sees.</p>
<h2>The three common cloud service models</h2>
<ul><li><strong>Infrastructure as a service (IaaS):</strong> Rent computing resources such as virtual machines, disks and networks. You normally manage the operating system and your applications.</li><li><strong>Platform as a service (PaaS):</strong> Deploy an application to an environment that handles much of the underlying infrastructure. You focus on your code and configuration.</li><li><strong>Software as a service (SaaS):</strong> Use a finished application through a browser or other client. Webmail and many collaboration platforms are examples.</li></ul>
<p>These categories are useful because they show which responsibilities belong to the provider and which remain with the customer. Real services sometimes combine more than one model.</p>
<h2>Why people choose the cloud</h2>
<p>A local retailer that launches an online store may need extra computing capacity during a sale but less capacity on ordinary days. Renting resources can make that adjustment easier than purchasing new hardware. Distributed teams can also access a shared service without maintaining a separate installation for every office.</p>
<p>Cloud costs are not automatically lower, however. Storage, data transfer, compute time, subscriptions and unused resources can all appear on a bill. Estimate the total cost instead of comparing only the advertised entry price.</p>
<h2>What to check before moving to the cloud</h2>
<ul><li>Which data will be stored, and who needs access to it?</li><li>What happens if the internet connection or service becomes unavailable?</li><li>Does the plan include backups, or must you configure them yourself?</li><li>Can you export files and application data if you change providers?</li><li>What limits and charges apply as your usage grows?</li></ul>
<h2>A simple way to get started</h2>
<p>Choose one small task first, such as storing a non-sensitive project folder or hosting a personal test website. Document the setup process, review account access and check that you can restore or export your data. Once you understand the service, decide whether it makes sense for larger projects.</p>
<h2>Cloud storage and cloud computing are not identical</h2>
<p>Cloud storage is a specific type of resource that lets people save and retrieve data using a remote service. Cloud computing is a broader term. It includes processing power, databases, application environments, networking and storage. A photographer uploading a portfolio uses storage; a company running a photo resizing service might also use cloud servers that process the uploaded images.</p>
<p>Some services synchronize files automatically between devices. Synchronization is convenient, but it is not the same as keeping an independent backup. A deliberate file deletion or an unwanted change may be synchronized too. When evaluating storage, understand whether the service includes previous versions or a recovery period.</p>
<h2>Public, private and hybrid cloud environments</h2>
<p>A public cloud offers services based on infrastructure operated by a provider for many customers. A private cloud is an environment dedicated to one organization. A hybrid approach combines environments, allowing an organization to use different resources for different workloads.</p>
<p>For example, a small publisher might host its public website with a cloud provider while maintaining certain editorial records in another environment. The important decision is not the name of the architecture but how the arrangement meets requirements for availability, maintenance, cost and data management.</p>
<h2>Elasticity, scalability and availability explained</h2>
<p>Scalability is the ability of a system to handle growth. Elasticity describes changing resource capacity as demand changes. If an online service becomes popular, an application may need more servers or a larger database to keep responding smoothly. When demand falls again, some systems can reduce capacity.</p>
<p>Availability describes whether users can access a service when they need it. Hosting an application in the cloud does not automatically guarantee uninterrupted operation. The design of the application, the services selected and recovery arrangements all contribute to its reliability.</p>
<h2>How to compare two cloud options</h2>
<p>Consider a team that needs a website and document collaboration. Paying for a document service may be sufficient for its everyday files, but it still needs a separate place to run the website. Rather than purchasing a complicated infrastructure plan immediately, the team can compare a managed hosting service with an environment that requires more technical administration.</p>
<p>List the expected storage, bandwidth, number of users and maintenance tasks. Write down who will respond when the website has a problem. Compare recurring charges, the effort of operating each option and the process for moving to another service. These practical considerations are often more useful than choosing the option with the longest feature list.</p>
<p>Cloud computing is not a single technology or a perfect answer for every situation. It is a collection of delivery models that make computing resources available when needed. Understanding your own requirements is the best starting point for choosing between them.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-learn-programming-faster', $article$
<p>Learning programming is not about memorizing hundreds of commands. It is about getting comfortable with breaking a problem into steps, expressing those steps in code and checking whether the result matches your intention. A steady practice routine can help you build that ability without jumping between endless courses.</p>
<h2>Choose a language for a specific goal</h2>
<p>Decide what you would like to build before choosing your first language. A personal web page is a natural reason to start with HTML, CSS and JavaScript. A small data-processing or automation project might lead you toward Python. The best starting point is the one that lets you practice with a goal you can explain in a sentence.</p>
<h2>Turn each lesson into a small experiment</h2>
<p>After learning variables, write a program that calculates the total price of several items. After learning conditions, make it apply a discount only when a particular rule is met. When you reach loops, extend the program to handle an arbitrary list of products. Changing something you understand is often more productive than copying an entire solution.</p>
<h2>Build projects that are small enough to finish</h2>
<p>A beginner project should have a clear output and only a few essential features. Try a unit converter, a personal reading list or a simple page that displays a filtered list of items. Write down what the project should do before writing code. Finish the basic version and test it before adding extra features.</p>
<h2>Learn to read error messages</h2>
<p>Errors are information, not evidence that you are failing. Identify the line mentioned in the message, inspect the values your program is working with and check what you expected to happen. If the problem is difficult to locate, temporarily simplify the program until you find the smallest example that still produces the error. Keep notes of the mistakes you make repeatedly.</p>
<h2>Use examples without becoming dependent on them</h2>
<p>Read working examples to discover patterns and see how other people organize code. Then close the example and recreate a simplified version from memory. Explain why each function or condition is needed. If an explanation feels unclear, return to that part of the lesson rather than memorizing it word for word.</p>
<h2>A practical weekly study routine</h2>
<ul><li>Start the week with one concept and several short exercises.</li><li>Spend the next sessions applying the concept to a project.</li><li>Set aside a session for testing and fixing problems.</li><li>At the end of the week, write a brief explanation of what you built and what remains confusing.</li></ul>
<h2>Understand the fundamentals in a useful order</h2>
<p>Most programming languages share several core ideas. First, learn how to represent information using variables and basic data types. Next, learn how decisions and repeated actions work through conditions and loops. Functions allow you to divide a program into reusable parts, while collections make it easier to work with several related values.</p>
<p>Do not try to cover every feature before using the language. Learn how to read input, make a calculation, store a result and display it. These small abilities combine into surprisingly useful programs. Once this foundation is comfortable, topics such as working with files, external libraries or databases are easier to approach.</p>
<h2>Practice describing a solution before coding it</h2>
<p>Suppose you want to make a program that tracks the books you have read. Begin by listing its actions in ordinary language: accept a book title, record its completion status, display the current list and allow an entry to be corrected. Each action gives you a specific programming problem.</p>
<p>Then consider awkward cases. What should happen when the title is empty, or when the same book appears twice? Should a completed book remain visible? Exploring these questions teaches you to think about the behavior of software rather than merely making code run once.</p>
<h2>Use a personal learning notebook</h2>
<p>Keep short entries that explain a concept in your own words, followed by a tiny example. Note why a mistake happened and how you corrected it. Useful entries describe a pattern you can recognize later, such as confusing a text value with a number or forgetting that a list can be empty.</p>
<p>Return to older entries regularly. Instead of reading the answer immediately, try to reproduce the example or predict its output. This makes review an active exercise rather than an activity that only feels familiar.</p>
<h2>Make progress visible over several weeks</h2>
<p>Save versions of your small projects as you improve them. One version might work with a fixed list of information; a later version might accept input, handle invalid entries and display clearer results. Comparing the versions gives you something concrete to review and helps you recognize which skills you have developed.</p>
<p>When you finish a project, explain its purpose, how to run it and one limitation that you might improve next. A simple README or short project note is enough. This practice introduces useful communication habits and gives you a record of your progress for future projects.</p>
<p>Measure progress by the problems you can solve independently, not the number of tutorials you finish. A small project that you can explain, debug and improve yourself is valuable evidence of real learning.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-build-a-simple-website', $article$
<p>A simple website does not need dozens of pages or complicated animations to be useful. Its first job is to help visitors understand what you offer, find the information they need and take the next step. Whether you are building a portfolio, a service business website or a personal blog, begin with that purpose.</p>
<h2>Plan the pages before choosing a design</h2>
<p>Write a short description of your intended audience and list the questions they are likely to have. A local service business may need a home page, a service page, an about page and a contact page. A portfolio may need project examples and a short profile instead. Give every page a distinct purpose so visitors do not have to search several pages for the same information.</p>
<h2>Choose your domain and hosting</h2>
<p>A domain is the address visitors type into a browser. Choose a name that is easy to spell and consistent with your identity. Hosting is the environment that delivers the website. Compare plans based on the expected type of website, support, storage, availability of HTTPS and backup options. Check renewal prices before committing.</p>
<h2>Select a suitable way to build the site</h2>
<ul><li><strong>Website builder:</strong> Useful when you want a visual editor and a small collection of standard pages.</li><li><strong>Content management system:</strong> Useful when several pages or regular articles need to be managed and updated.</li><li><strong>Static or custom website:</strong> Useful when you want direct control over code and have the time or skills to maintain it.</li></ul>
<p>There is no requirement to use the most powerful option. Choose the one you will actually be able to operate after launch.</p>
<h2>Write the content and design around it</h2>
<p>Put the clearest explanation of the page near the top. Use descriptive section headings, readable text and relevant images. Keep navigation consistent and make links recognizable. For example, a painter's service page can describe the services offered, show genuine examples, explain the enquiry process and include a clear contact link.</p>
<h2>Test the site before publishing</h2>
<ul><li>Open every page on a phone and a desktop-sized screen.</li><li>Follow the navigation and check that each link works.</li><li>Submit a test enquiry and confirm that it reaches the intended destination.</li><li>Review spelling, page titles and image alternative text.</li><li>Check that images are sensibly sized and the layout remains readable while they load.</li></ul>
<h2>Maintain the site after launch</h2>
<h2>Example: structure for a small local business website</h2>
<p>Consider a fictional bicycle repair shop. Its home page can summarize the types of repairs it undertakes and point visitors to a service page. The service page can explain what a basic tune-up covers and how customers can request an estimate. A contact page can provide opening information, directions and a clear way to make an enquiry.</p>
<p>Rather than creating many almost identical pages for every surrounding neighborhood, the shop can begin with a few detailed pages that genuinely answer customer questions. Real photographs of completed work, a clear booking explanation and accurate business information give visitors a reason to trust the website.</p>
<h2>Use a consistent visual and content structure</h2>
<p>Choose a small set of colors, type sizes, button styles and spacing rules. Use heading levels in a logical order rather than selecting headings only for their appearance. Ensure that text can be read comfortably against its background, and do not communicate an important instruction by color alone.</p>
<p>Give images a purpose. A decorative photograph may help establish the mood, while an image of a completed project can communicate the quality or style of the work. Alternative text should describe the meaningful content of informative images. Avoid adding large images that tell the visitor nothing about the service.</p>
<h2>Prepare each page for discovery</h2>
<p>A descriptive page title helps someone understand what the page contains. A concise description can summarize its purpose. Use natural wording in headings and answers rather than repeating the same phrase through every paragraph. Helpful internal links connect related material, such as a service overview linking to a detailed explanation.</p>
<p>Before publishing, review the site as a first-time visitor. Can you reach the most important pages from the navigation? Is there a logical way to return to the home page? Are important pages accessible without requiring a visitor to know their exact addresses?</p>
<h2>Make the website easy to maintain</h2>
<p>Identify which person will update prices, contact information and opening hours. Keep a simple record of where the domain, hosting and website files are managed. If a contact form is included, determine who receives messages and how those messages are handled. A beautiful site that nobody can maintain quickly becomes out of date.</p>
<p>Set realistic plans for future additions. A blog is useful when the business has genuine questions to answer or experiences to share, but publishing articles merely to fill space can make navigation less helpful. Improving a small number of existing pages is often a sensible next step after launch.</p>
<p>Keep contact details and service information current, review feedback and maintain backups. When adding a new page, link it from a logical location so it can be found. A successful simple website grows from a collection of useful, well-maintained pages, rather than unnecessary complexity.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-manage-time-better', $article$
<p>Time management is often less about finding extra hours and more about deciding what deserves your attention. A realistic schedule helps you finish important work while leaving space for unexpected problems, everyday responsibilities and rest.</p>
<h2>Separate important work from busy work</h2>
<p>Start by writing down the tasks you have already committed to. Identify deadlines, tasks that affect other people and tasks that move your main goals forward. Choose a few meaningful outcomes for the day instead of giving every item the same priority. Replying to routine messages may be necessary, but it does not have to occupy the entire morning.</p>
<h2>Estimate the time your tasks really require</h2>
<p>A task described as "finish presentation" can hide research, writing, design and review. Break it into steps and give each step an estimate. After completing the task, compare the estimate with the actual time. This simple habit can reveal why schedules repeatedly become too crowded.</p>
<h2>Use focused work periods</h2>
<p>When possible, reserve a portion of the day for work that needs concentration. Close unrelated tabs, silence nonessential notifications and keep the materials for the current task within reach. If an unrelated thought appears, write it down for later rather than immediately changing tasks.</p>
<p>Choose a work period that suits your environment. A person who handles customer enquiries may need shorter periods than someone who can arrange a quiet afternoon. There is no single correct duration.</p>
<h2>Make a schedule with room for change</h2>
<p>Imagine that you have one report, two calls and several routine emails to complete. You might reserve your clearest uninterrupted period for the report, prepare for the calls in advance and handle the emails together. Leave a gap between commitments for follow-up work or delays. A completely full schedule offers no flexibility when something changes.</p>
<h2>Review your commitments regularly</h2>
<ul><li>At the beginning of the day, check the calendar and choose the main priorities.</li><li>When new work arrives, decide which existing task it replaces or whether it can wait.</li><li>At the end of the day, record what is complete and identify the next useful action for unfinished work.</li><li>Each week, review recurring tasks and remove avoidable duplication.</li></ul>
<h2>Use a simple framework for choosing tasks</h2>
<p>Try separating your list into tasks that must happen today, tasks that should happen soon and tasks that can wait. The first group should contain genuine deadlines and commitments, not every task that feels urgent. If everything appears in that group, check the consequences of delaying each item and discuss conflicting deadlines with the people involved.</p>
<p>For example, an employee who has promised to send a document before lunch may put that first. Research for a project due in two weeks can receive a scheduled block later. Browsing tools for a future idea might remain on the waiting list. Such distinctions are useful because they prevent interesting but less important tasks from overtaking commitments.</p>
<h2>Reduce friction before beginning a difficult task</h2>
<p>It is easier to begin when your next action is obvious. Instead of leaving a task named "prepare client proposal," write "review the client brief and list the three required sections." Gather the relevant files and notes before your work period starts. That way, the first few minutes belong to the work rather than locating its materials.</p>
<p>For recurring tasks, create a short checklist. Someone who prepares weekly updates might have a sequence for collecting information, reviewing figures, writing the summary and checking recipients. The checklist reduces the need to make the same small decisions every time.</p>
<h2>Handle interruptions without losing the whole day</h2>
<p>Some interruptions are important, especially when they affect another person's work. When a message arrives, decide whether it requires immediate attention, whether it can wait for a planned communication period or whether someone else is better placed to respond. If you need to stop a task, leave a short note describing your current progress and the next action.</p>
<p>Suppose you are halfway through checking a long report when an urgent call comes in. A note such as "finished sections one and two; next verify the sources in section three" makes returning to the report much easier than starting the review from the beginning.</p>
<h2>Track outcomes rather than every minute</h2>
<p>You do not need a detailed productivity tracker to notice whether your system is working. Keep a simple record of the important tasks you planned and completed. Look for patterns: perhaps meetings consistently leave too little preparation time, or several small tasks take longer because they are scattered throughout the day.</p>
<p>Use that information to make one adjustment at a time. Move a recurring task, reduce avoidable meetings or allow more time for review. Try the adjustment for a few days before changing the entire system. A useful approach should fit the responsibilities you actually have and allow you to recover from days that do not go to plan.</p>
<p>The goal is not to keep yourself busy from morning until night. A good system makes responsibilities visible, supports realistic commitments and helps you spend time on work that matters. Adjust it when your situation changes rather than treating the schedule as a rigid rule.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-make-a-resume', $article$
<p>A resume is a concise record of the skills, experience and achievements that make you suitable for a role. A recruiter should be able to find the most relevant information quickly, even if they are reading several applications in a short period of time.</p>
<h2>Begin with the role you are targeting</h2>
<p>Read the job description and identify the responsibilities, required skills and any essential qualifications. For a customer support role, for example, experience handling enquiries and documenting resolutions may be more relevant than an unrelated project. Use the employer's requirements to decide which accurate details deserve space.</p>
<h2>Organize your resume clearly</h2>
<ul><li>Contact information: your name and professional contact details.</li><li>Professional summary: a brief introduction focused on relevant experience, when useful.</li><li>Experience: relevant roles, employers, dates and responsibilities or outcomes.</li><li>Education and training: qualifications that support the application.</li><li>Skills or projects: tools, abilities and completed work relevant to the role.</li></ul>
<p>Students and career changers may prefer to place relevant projects or education before employment history. Experienced candidates often benefit from presenting the most recent relevant roles first.</p>
<h2>Show what you actually contributed</h2>
<p>Instead of using a vague statement such as "responsible for website updates," describe the work. An example is "Updated product information, checked page links and coordinated corrections with the content team." Add numbers when they are accurate and meaningful. Do not invent percentages, sales figures or qualifications to make an achievement sound stronger.</p>
<h2>Make the document easy to scan</h2>
<p>Use a consistent typeface, clear headings and comfortable spacing. Avoid squeezing information into a tiny font. A short document is usually easier to read, but a longer resume can be appropriate when additional experience is directly relevant. Follow any page limit or file-format guidance in the job posting.</p>
<h2>Tailor without rewriting your entire history</h2>
<p>Keep a master list of your roles, projects and achievements. For each application, select the items that answer the job requirements most directly. Use relevant terminology naturally when it accurately reflects your experience. If you have a portfolio, check that the link is current and that the examples can be opened.</p>
<h2>Complete a final review</h2>
<p>Check the dates, employer names, spelling, contact details and formatting. Open the final file on another device if possible. Ask someone to read it and explain what kind of role they think you are applying for. Their answer can help you identify vague sections or irrelevant details.</p>
<h2>Write experience bullets using a clear structure</h2>
<p>A practical way to describe a role is to begin with an action, explain the work and include the outcome when you know it. For example, someone who helped manage a library could write, "Organized the book inventory and created a checkout checklist for volunteers." The statement shows the activity and the context without making claims about results that were never measured.</p>
<p>If you have reliable numbers, include them where they clarify the scale of the work. For instance, an applicant might state that they maintained records for a team of twelve instead of saying they managed many records. If information is confidential, describe the scale in a way that is permitted and does not identify private details.</p>
<h2>What to include when you have limited experience</h2>
<p>Someone applying for a first job may not have a long employment record. Relevant coursework, personal projects, volunteer work and internships can still illustrate useful abilities. Explain the problem each project addressed, the work you performed and the result you can demonstrate. A basic website that you built and maintained is evidence of practical experience, even if it was not a paid assignment.</p>
<p>Be clear about the type of experience. A personal project should be labeled as a project, not presented as employment. If you completed work with a group, distinguish your contribution from the group's overall outcome.</p>
<h2>Present career changes and employment gaps honestly</h2>
<p>Changing fields often means selecting transferable experience rather than starting from an empty page. A former retail employee moving into office administration may highlight scheduling, record keeping and customer communication. The summary can explain the direction of the application without claiming professional experience in the new field.</p>
<p>Employment history should use accurate dates. A short explanation of a period spent studying, providing family care or completing independent work may be relevant, but you do not need to disclose unrelated personal information on a resume.</p>
<h2>Example of tailoring one resume to different roles</h2>
<p>Imagine an applicant who worked at a small business, updated its website and helped with customer requests. For a digital content role, they might emphasize the pages they maintained, how they checked information and the tools they used. For an administrative role, they might emphasize organizing records and responding to enquiries. The employment history remains the same; the selection and ordering of details change.</p>
<p>Keep the final document focused on the advertised position. Read every bullet and ask whether it gives the employer useful information. If a statement is repetitive or unrelated, leave it in the master resume and use the available space for something more relevant in the application.</p>
<p>A strong resume is not a list of impressive phrases. It presents truthful, relevant evidence in an organized format and makes the next conversation easier for both you and the employer.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('how-to-stay-organized', $article$
<p>Being organized does not mean keeping every surface perfectly clean or planning every minute of the day. It means having reliable places for important information and belongings so you can find them when needed. The best system is usually simple enough to maintain even on a busy day.</p>
<h2>Create one place for upcoming commitments</h2>
<p>Choose a calendar for appointments, deadlines and events. Add new commitments as soon as you agree to them, including any details needed to prepare. Check the calendar at a regular time each day. Avoid using separate calendars that are difficult to reconcile unless there is a clear reason to keep them apart.</p>
<h2>Keep a separate list of actions</h2>
<p>A calendar answers the question of when something happens. A task list answers the question of what you need to do. For example, a dentist appointment belongs on the calendar, while collecting a document for the appointment belongs on the task list. Keeping these two types of information distinct reduces confusion.</p>
<h2>Give frequently used items a home</h2>
<p>Notice which items you spend the most time searching for. Keys, chargers, important paperwork and stationery are common examples. Select a convenient place for each group and return items there after use. A storage location that is difficult to reach will be harder to maintain than one near the place where the item is normally used.</p>
<h2>Build a short daily reset</h2>
<p>At the end of the day, put away items that have moved, review tomorrow's commitments and return unfinished work to your task list. The purpose is to make tomorrow easier, not to complete every remaining task. If the reset starts taking too long, identify the source of the repeated clutter and change the system instead.</p>
<h2>Organize digital information as well</h2>
<p>Use a small number of clearly named folders for active projects, personal documents and archived material. Give files descriptive names rather than relying on "final" or "new document." Keep important records in an appropriate backed-up location and avoid deleting documents unless you know you no longer need them.</p>
<h2>Review and simplify occasionally</h2>
<ul><li>Move finished tasks out of your active list.</li><li>Check for appointments or deadlines that have changed.</li><li>Archive completed project material so it does not hide current work.</li><li>Reconsider a storage area that repeatedly becomes cluttered.</li></ul>
<h2>Design an organization system around common problems</h2>
<p>Begin with a problem you can describe clearly. Perhaps you regularly forget a school form, cannot find a receipt or lose time opening several apps to check upcoming commitments. Each problem needs a particular solution. Buying another notebook or storage box without understanding the cause may give you one more thing to manage.</p>
<p>If paperwork repeatedly disappears from a shared table, for example, create an obvious place for documents that need attention. When a document arrives, decide whether it requires action, should be stored as a record or can be discarded. The system works when the documents move through it instead of remaining in the same tray indefinitely.</p>
<h2>Keep active and inactive belongings separate</h2>
<p>Not every useful item needs to be within arm's reach every day. Store the materials you currently use in accessible locations and keep occasional supplies somewhere less prominent. A person who works at home might leave a current notebook and charger on the desk while storing spare cables and completed paperwork in a labeled drawer.</p>
<p>Be cautious with items that belong to other people. A shared storage area needs agreements about where things go and what can be moved. Organization becomes frustrating when one person changes a system without telling the others who rely on it.</p>
<h2>Use routines for recurring responsibilities</h2>
<p>Create a short sequence for chores or administrative tasks that occur repeatedly. For example, a weekly household review could include checking the shopping list, reviewing upcoming appointments and returning borrowed items. The sequence does not need to be elaborate. It should remind you of the few responsibilities that are easy to overlook.</p>
<p>Attach a routine to an existing activity when that feels natural. Checking tomorrow's calendar after clearing the evening workspace can be easier to remember than setting a separate reminder for every small action. Change the routine if the timing does not fit your life.</p>
<h2>Build a system you can recover when it falls behind</h2>
<p>Travel, illness, deadlines and ordinary changes in plans can interrupt even a useful arrangement. Instead of trying to reorganize your entire home or computer at once, begin by identifying immediate commitments and locating the things you will need for them. Move other unresolved items into a temporary review list or designated area.</p>
<p>Choose the next small section to reset, such as the desk, calendar or active project folder. Resume your usual routine when you are ready. This recovery approach avoids treating a temporary disruption as a reason to abandon an otherwise helpful set of habits.</p>
<p>Periodically ask whether each part of your system saves time or simply creates maintenance work. Retain the parts that make important belongings and decisions easier to manage, and simplify those that no longer serve a practical purpose.</p>
<p>An organization system should reduce the effort required to manage daily life. Start with the areas causing the most inconvenience and improve them one at a time. A few consistent habits are more useful than a complicated collection of tools that you eventually stop using.</p>
$article$);

-- Protect the existing site: do not create article records or update video-linked articles.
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
        RAISE EXCEPTION 'At least one expected article slug is missing; no update applied';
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

# PostgreSQL writes the archive inside its container, and Docker copies it
# without Windows PowerShell changing the binary archive encoding.
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupName = "articles-before-batch01-$stamp.dump"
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
Write-Host 'Done. Only body_html was updated for the six checked article records. No container restart required.'
