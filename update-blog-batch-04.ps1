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

INSERT INTO editorial_patch (slug, body_html) VALUES ('basics-of-cyber-security', $article$
<p>Cybersecurity is the practice of protecting devices, accounts and information from unauthorized access, damage or loss. For an individual or a small organization, it begins with understanding what needs protection and developing a few reliable habits. You do not need to become a security specialist to make everyday decisions about passwords, software updates and unexpected requests for information.</p>
<h2>Identify the accounts that matter most</h2>
<p>Start with the accounts you rely on for communication, important documents and other essential services. An email account deserves particular attention because many other services use email for account recovery. Consider what information each account contains, who is permitted to access it and how you would recover access if you lost a device.</p>
<p>Make a private list of important services and their recovery methods. The list does not need to contain passwords. Its purpose is to help you remember which accounts should be reviewed when your phone, computer or contact information changes.</p>
<h2>Use distinct passwords for different services</h2>
<p>Reusing the same password creates a problem if it is exposed through one service: unrelated accounts may then be affected. Create long, difficult-to-guess passwords that are different for each account. A reputable password manager can generate and store passwords, reducing the need to remember many individual credentials.</p>
<p>Protect the password manager itself according to its instructions and understand the recovery options before you depend on it. When a service offers an account protection feature, review how it works and what you would need if your usual device became unavailable.</p>
<h2>Add a second layer of account protection</h2>
<p>Multifactor authentication requires additional evidence of identity beyond a password. Depending on the service, this might involve an authenticator application, a compatible security key or another supported method. It makes a stolen password less useful, although no single feature prevents every type of compromise.</p>
<p>Follow the service's instructions for configuring and testing the authentication method. Store recovery codes appropriately when the service provides them. Treat unexpected authentication requests with caution. If you did not attempt to sign in, do not approve a request simply because a message tells you that doing so is urgent.</p>
<h2>Keep software and devices updated</h2>
<p>Updates can correct software defects, including security vulnerabilities. Review the update options on the devices, browsers and applications you use. Where appropriate, enable automatic updates from the trusted software provider, or arrange a regular time to install legitimate updates.</p>
<p>Not every message that claims an update is available is trustworthy. If an unexpected webpage or message tells you to install software, use the application's own settings or the provider's established support channel to verify the request. Avoid downloading unknown files merely because they appear to address a security problem.</p>
<h2>Recognize attempts to obtain information or access</h2>
<p>Phishing is an attempt to persuade someone to reveal information, open harmful material or take an action for an untrusted party. A message may claim that an account will be closed, a payment must be verified or an unexpected delivery needs attention. Appearance alone does not prove that the message is genuine.</p>
<p>Pause before responding to such requests. If a message appears to come from a business you use, contact that business using an address, application or phone number you independently recognize. Do not use the contact details in the suspicious message to establish its authenticity. Sensitive credentials and verification codes should not be shared in response to unsolicited requests.</p>
<h2>Keep recoverable copies of important files</h2>
<p>Identify which documents and photographs would be difficult to replace if a device became unavailable. Maintain copies in an appropriate separate location, and understand whether changes to the original files are synchronized to those copies. Test the process by opening a small selection of backed-up files.</p>
<p>A backup arrangement should make sense for the sensitivity of the information and the people who need access to it. Remove access to copies when it is no longer required. Having a large amount of storage is less useful than knowing you can retrieve an important file when necessary.</p>
<h2>Prepare for a suspected account problem</h2>
<p>If you notice an unfamiliar sign-in or activity that you did not authorize, use the service's established account recovery and support processes. On an organization-managed device or account, report the problem to the responsible technology team. If a payment or financial account may be involved, contact the financial institution through a verified channel promptly.</p>
<p>Keep a record of what you noticed and when, without posting private codes or credentials. Different services have different recovery procedures, so avoid following generic instructions from an unknown person who claims to be able to restore any account.</p>
<h2>Maintain a simple security routine</h2>
<ul><li>Review important accounts and the methods used to recover access.</li><li>Keep software supplied by trusted providers up to date.</li><li>Question unexpected requests for sensitive information or account approval.</li><li>Check that important files can be recovered from your backup arrangement.</li></ul>
<p>The <a href="https://www.cisa.gov/sites/default/files/2024-09/Secure-Our-World-4-Easy-Ways-Stay-Safe-Online-Tip-Sheet.pdf">CISA Secure Our World guide</a> provides additional information on common protective habits. Cybersecurity is an ongoing process rather than a one-time installation. Build habits that you can maintain, use reliable support when something looks suspicious and review your arrangements as devices and accounts change.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-email-security', $article$
<p>Email is used for everyday communication, work, account recovery and receiving important documents. This makes an inbox valuable to its owner and potentially useful to someone trying to obtain unauthorized access. Email security involves protecting the account itself, recognizing suspicious messages and handling information appropriately when sending or receiving it.</p>
<h2>Understand why an email account needs protection</h2>
<p>Many online services send password reset messages to an email address. If someone obtains access to that inbox, other accounts may be at risk. An email account can also contain private conversations, contact details, invoices and information about the people and organizations with which you communicate.</p>
<p>Review the recovery information associated with your email account. If your phone number or alternative email address changes, make any necessary updates using the provider's official account settings. Know how to contact the provider or your organization's support team without having to rely on links in an unexpected message.</p>
<h2>Protect the account at sign-in</h2>
<p>Use a long, unique password for email rather than a password used for several unrelated services. Enable an additional authentication method supported by the provider. This may require another approved device or security method when signing in.</p>
<p>Understand how the recovery process works before changing devices or removing an existing authentication method. If an unexpected message requests a sign-in code or asks you to approve access you did not initiate, do not grant that access. Open the email provider's recognized website or application independently when you need to review activity.</p>
<h2>Notice the context of an unexpected message</h2>
<p>Phishing messages often try to make a recipient act before taking time to verify a request. An email may say that an invoice needs immediate payment, an account will be suspended or a document must be opened to receive important information. Such messages can resemble legitimate communication and may refer to a familiar brand or person.</p>
<p>Ask whether the message was expected and whether the request matches your relationship with the sender. An unfamiliar request for sensitive documents or a sudden change to financial instructions deserves further verification even if the sender's displayed name looks familiar.</p>
<h2>Check links and attachments before interacting</h2>
<p>A displayed name or logo is not proof of the origin of a message. Review the actual sender information, but recognize that even an account you know could have been compromised. Avoid opening unexpected attachments or following a link when you are unsure whether the request is genuine.</p>
<p>Instead, reach the organization through a known application, saved address or independently verified contact method. For a work-related request, contact the relevant colleague or department through the established internal communication channel. If they did not make the request, follow the organization's process for reporting suspicious messages.</p>
<h2>Be careful when a message requests financial or private information</h2>
<p>Consider a business that regularly receives invoices from a supplier. If a new message says that payment details have changed, the recipient should verify the change with the supplier using established contact information rather than relying on the contact details in that particular email.</p>
<p>The same care applies to messages requesting passwords, account verification codes, copies of identification or other sensitive information. A request's urgency does not establish that the sender has the authority to receive the requested data. Use a verified process appropriate to the information involved.</p>
<h2>Manage what you send through email</h2>
<p>Before sending a document, confirm that the recipient is correct and is permitted to receive it. Check attachments against the intended message so you do not accidentally send the wrong file. When an organization provides a specific way to share sensitive information, follow that process rather than attaching it to an ordinary email without checking.</p>
<p>Review how shared accounts, delegated access and automatic forwarding are used. If someone no longer needs access to a work inbox, the responsible administrator should update permissions according to the organization's established procedures. Personal accounts also benefit from reviewing connected applications and unfamiliar forwarding settings when appropriate.</p>
<h2>Respond appropriately to a suspected problem</h2>
<p>If you believe an email account has been compromised, use the email provider's established account recovery process. Check whether access arrangements or recovery information have been altered, and contact the appropriate support team if you are unsure how to proceed. For financial exposure, contact the affected financial institution promptly through a verified channel.</p>
<p>Report suspicious messages using the reporting option provided by your email service or organization. Avoid replying to an unknown sender to confront them, and do not forward suspicious attachments to unrelated recipients. When a support team requests evidence, follow its instructions for sharing the relevant information safely.</p>
<h2>Build a routine that reduces avoidable mistakes</h2>
<ul><li>Review important account settings and recovery methods periodically.</li><li>Check the context of unanticipated requests before opening material or sharing information.</li><li>Verify unusual changes to payment or contact details independently.</li><li>Keep the applications used to access email updated through trusted providers.</li></ul>
<p>For more examples of suspicious messages and appropriate responses, see the <a href="https://consumer.ftc.gov/articles/how-recognize-avoid-phishing-scams">FTC guide to recognizing and avoiding phishing scams</a>. Helpful email security is based on account protection, independent verification and careful handling of information. These habits support normal communication while reducing the chance of acting on a misleading request.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('understanding-social-media-privacy', $article$
<p>Social media makes it possible to communicate with friends, follow organizations and share experiences with different audiences. Privacy settings influence who can discover an account, view its content or interact with it. Understanding these settings can help you decide which information to make available and which information to keep within a smaller group.</p>
<h2>Decide why you use each social media account</h2>
<p>Start by considering the purpose of a particular profile. A public account for a business may be intended for potential customers, while a personal account may be used mainly for communication with friends and family. The preferred visibility of posts and contact information may differ depending on these purposes.</p>
<p>Write down the types of information you are comfortable sharing on each account. Consider whether an employer, customer, stranger or someone who knows your family could see the information. Keeping public and private activities distinct where practical can make these decisions easier.</p>
<h2>Review the audience for profile details and posts</h2>
<p>Look for privacy or account settings in the platform's recognized application or website. The available options and names may differ between services. Review settings that control who can view your profile, see individual posts or send connection requests. Do not assume that the default setting reflects your personal preferences.</p>
<p>Some services offer an audience choice when publishing a post, such as a selected group or a wider audience. Check the audience when sharing material that is not intended to be public. Remember that people who can see a post may be able to record, copy or share it outside the original audience.</p>
<h2>Consider which information is necessary for your profile</h2>
<p>A social media account may ask for details that are not necessary for every type of interaction. Consider which contact details, personal dates or details about your routine need to be visible to other users. A public professional profile might reasonably include a business email address without including an unrelated personal phone number.</p>
<p>Review older content as well as new information. Photos, public replies and previous profile details can reveal information that was appropriate to share at one time but is no longer relevant. Use available settings for older posts where appropriate, while recognizing that earlier copies may remain with other people.</p>
<h2>Understand location information and device permissions</h2>
<p>A social media application may request access to location information for particular features. Review both the application's own settings and the permissions available in your device's operating system. Decide whether a feature actually needs access to your location and whether that access should continue when the feature is not being used.</p>
<p>Think about what is visible within a photograph itself. A background may reveal an address, school name or workplace even when you did not deliberately add a location label. Check photographs and videos before publishing information that you would prefer to keep private, including details relating to other people.</p>
<h2>Review connected applications and account access</h2>
<p>Some online services allow you to sign in using an existing social media account or connect an application to your profile. Review the connected services and the access they are permitted to use. If you no longer use an application, check the platform's established procedure for removing its connection.</p>
<p>Understand what happens when access is removed. It may prevent future access through that connection, but it does not necessarily remove information that was already provided to another service. Review the connected service's own account and privacy arrangements if you need to manage information held by it.</p>
<h2>Protect the account and review unexpected activity</h2>
<p>Use a distinct password and the additional account protection options provided by the service. Review available account activity and recovery information when you notice unfamiliar behavior. If a friend sends an unusual message requesting money, private details or a verification code, verify the request through a separate trusted method.</p>
<p>An impersonator may create an account that resembles an existing profile. If you encounter a suspicious account or message, use the platform's available reporting and blocking tools when appropriate. A familiar photograph or displayed name should not be the only reason to treat a request as authentic.</p>
<h2>Respect the privacy of other people</h2>
<p>Consider whether people shown in photographs have agreed to the intended use, especially when sharing personal occasions with a wider audience. Avoid posting identifying details about another person simply because they appear in a picture or have been mentioned in a conversation.</p>
<p>Review tagging and mention settings if the platform provides them. Understand whether you can limit who tags you, review certain tagged content or manage how it appears on your profile. Communicate your own preferences with friends and colleagues rather than assuming everyone has the same expectations.</p>
<h2>Review privacy settings as your needs change</h2>
<ul><li>Check account visibility and the audiences for posts.</li><li>Review permissions involving location, contacts and connected applications.</li><li>Review account recovery details and available sign-in protection.</li><li>Consider older public content and the information it reveals.</li></ul>
<p>Additional guidance is available in the <a href="https://onlinesafety.internetsociety.org/protecting-your-privacy-and-security/control/">Internet Society resource on controlling what you share online</a>. Privacy on social media is a continuing set of decisions, not a guarantee provided by one switch. Choose appropriate audiences, review the information you share and adapt your account settings when your activities, responsibilities or preferences change.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('healthy-sleep-habits', $article$
<p>Sleep is part of everyday health and well-being, and both the amount of sleep and how restorative it feels matter. A sleep routine can help create conditions that support rest, but it is not a cure for every sleep problem. People have different schedules, health conditions and responsibilities, so an appropriate routine should be flexible enough to fit individual circumstances.</p>
<h2>Make enough time available for sleep</h2>
<p>The amount of sleep people need varies with age and individual circumstances. The US Centers for Disease Control and Prevention (CDC) notes that adults aged 18 to 60 generally need at least seven hours a day. Recommendations are different for children, teenagers and older age groups.</p>
<p>Consider when you usually need to be awake and whether your schedule leaves a realistic opportunity for sleep. A routine that always leaves too little time for rest may be difficult to improve using bedroom changes alone. If you have responsibilities that affect your sleep schedule, consider which adjustments are possible rather than comparing your circumstances with someone else's routine.</p>
<h2>Develop a reasonably consistent schedule</h2>
<p>Going to bed and getting up at similar times can support a regular sleep routine. Start by observing the schedule you already follow. Identify whether changes between workdays and days off, late activities or unexpected early commitments regularly affect the time available for rest.</p>
<p>Choose a routine that fits your responsibilities and leaves an appropriate opportunity for sleep. If you need to work unusual hours, your situation may require a different approach from someone who works a regular daytime schedule. People experiencing ongoing sleep difficulties because of shift work or other circumstances can discuss their needs with a healthcare professional.</p>
<h2>Prepare a comfortable sleeping environment</h2>
<p>Consider the room's light, noise and temperature. A dark, reasonably quiet and comfortable environment may help some people settle at night. Small changes, such as adjusting curtains or moving an unnecessary source of noise away from the sleeping area, may make a room more suitable for rest.</p>
<p>Choose arrangements that are practical and safe for everyone who uses the space. For example, a shared room may require different solutions from a private bedroom. A suitable sleeping environment should support ordinary comfort rather than requiring expensive products or a particular style of decoration.</p>
<h2>Make the transition from daytime activities easier</h2>
<p>Some people find it useful to have a short period before bed for preparing for the next day, reading something relaxing or completing normal evening activities. The aim is not to force sleep to arrive at a particular moment but to reduce unnecessary activity and give yourself an opportunity to settle.</p>
<p>The CDC recommends switching off electronic devices at least half an hour before bedtime as one potential healthy habit. If late notifications or work messages regularly interrupt your evening, explore practical ways to reduce those interruptions while remaining available for responsibilities that genuinely require attention.</p>
<h2>Review evening habits without imposing rigid rules</h2>
<p>Caffeine, alcohol and late activities can affect sleep, and the timing of these effects can differ between individuals. If you suspect that caffeine later in the day is interfering with rest, consider whether changing the timing of caffeinated drinks is practical for you. The CDC advises against large meals and alcohol close to bedtime as part of its general sleep guidance.</p>
<p>Do not treat these suggestions as a requirement to skip meals or ignore hunger. Maintain ordinary nourishment and consider your personal needs. If you have a medical condition, take medication or have concerns about how food, drinks or substances affect your sleep, seek guidance relevant to your individual circumstances.</p>
<h2>Observe sleep rather than trying to control every detail</h2>
<p>It may be useful to keep a brief record of when you go to bed, when you wake up and how rested you feel during the day. Note circumstances that might affect sleep, such as travel, changing work schedules or important responsibilities. This may help you describe patterns more clearly if you want to discuss them with a healthcare professional.</p>
<p>Do not assume that a single difficult night means your entire routine is failing. Sleep can vary from day to day. Focus on patterns over time, and avoid turning the process of tracking sleep into another source of pressure.</p>
<h2>Know when to ask for professional advice</h2>
<p>Persistent difficulty falling asleep or staying asleep, repeated unrefreshing sleep, or sleepiness that affects daily life deserves attention. A sleep habit article cannot diagnose the cause. Speak with a qualified healthcare professional if sleep problems continue or interfere with your well-being, especially if you have concerns about breathing during sleep or other symptoms.</p>
<p>Do not use sleepiness as a reason to take risks during activities that require alertness. If you are too sleepy to drive or operate machinery safely, avoid doing so. Choose a safe alternative and seek advice about continuing problems.</p>
<h2>Build a routine that fits your circumstances</h2>
<p>Start with manageable changes: provide enough time for rest, consider your surroundings, reduce unnecessary interruptions and make your schedule more consistent where possible. The <a href="https://www.cdc.gov/sleep/about/">CDC overview of sleep and healthy sleep habits</a> provides age-specific recommendations and further guidance. A useful sleep routine supports rest without creating unrealistic expectations, and professional evaluation is important when ordinary habits are not enough to address ongoing difficulties.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('home-workout-beginner', $article$
<p>Starting physical activity at home can be a practical option for adults who want to move more without commuting to a dedicated exercise facility. A home routine can include simple activities performed in a suitable space, with intensity adapted to the person's current abilities and circumstances. The aim of a beginner routine is to build familiarity and consistency, not to perform increasingly difficult movements as quickly as possible.</p>
<h2>Choose activities that fit your abilities</h2>
<p>Consider your current activity level and any circumstances that may influence what you can do safely. If you have been inactive for a long time, start with activity that feels manageable and increase gradually. People with health conditions, injuries or other concerns should ask a qualified healthcare professional about suitable activities when necessary.</p>
<p>A home workout can include walking, comfortable mobility activities and simple strengthening movements. It does not have to involve jumping, heavy equipment or rapid changes of direction. Choose movements that you can understand and perform in an appropriate environment, and adapt the plan if a movement is not suitable for you.</p>
<h2>Prepare a safe space before starting</h2>
<p>Choose an area with enough room for the intended movements and remove obstacles such as loose objects or cables. Use appropriate footwear or other arrangements according to the activity and surface. If an activity involves a chair or other support, make sure the support is stable and suitable for the way it will be used.</p>
<p>Keep your phone or other means of requesting assistance accessible if appropriate for your circumstances. If you follow an exercise video, watch the unfamiliar movements first so you understand what is required before attempting them. Do not try to match the speed or difficulty of a demonstration that is beyond your current ability.</p>
<h2>Begin with gentle movement</h2>
<p>Start a session with easy movement rather than immediately attempting a demanding exercise. For some people, walking around the room at a comfortable pace or moving their arms and shoulders gently may provide a suitable transition into activity. Choose movements appropriate for your own mobility and circumstances.</p>
<p>Use the opening part of the session to notice how you feel that day. If you feel unwell, experience pain or cannot move comfortably, do not force yourself to complete the planned session. Adjust your activity or seek appropriate advice instead of assuming that every planned exercise must be performed.</p>
<h2>Include different types of physical activity</h2>
<p>Aerobic activity involves moving in a way that increases breathing and heart rate. Examples that may be accessible at home include walking in an appropriate space or doing a low-impact activity you enjoy. Strengthening activities involve working muscles against resistance, which can include a person's own body weight.</p>
<p>Examples of introductory strengthening activities can include standing up from a suitable chair or gently pressing against a stable wall, when appropriate. These examples are not a prescription for every person. The correct activity, range of movement and amount of effort depend on your ability, health and any relevant advice from a qualified professional.</p>
<h2>Start with short, manageable sessions</h2>
<p>Begin with an amount of activity that fits your current ability and schedule. Someone who is not used to regular exercise may find a short period of easy movement more manageable than trying to complete a long workout immediately. Pause when needed, and give yourself time to recover between activities.</p>
<p>As a general reference, the CDC describes adult physical activity guidelines that include moderate-intensity aerobic activity and muscle-strengthening activities. These are population-level recommendations, not a requirement to reach the full amount on the first day. Build up gradually and seek individualized advice if you have a condition that may affect the appropriate level of activity.</p>
<h2>Notice signs that an activity needs adjustment</h2>
<p>Pay attention to how a movement feels rather than concentrating only on the number of repetitions. If a particular movement is uncomfortable or you cannot perform it with control, choose an easier option or stop that activity. There is no benefit in forcing a movement simply because it appears in a beginner exercise list.</p>
<p>Stop exercise and seek urgent medical help if you develop concerning symptoms such as chest pain, fainting or severe breathing difficulty. If you repeatedly experience discomfort or other symptoms during exercise, ask a healthcare professional for guidance before increasing the difficulty.</p>
<h2>Build a schedule that allows ordinary recovery</h2>
<p>Choose times when exercise does not conflict with your responsibilities. Keep the routine flexible, and avoid using a missed session as a reason to attempt an excessively difficult session afterward. It is reasonable to change a plan when you are unwell, tired or unable to carry out the activities safely.</p>
<p>Make regular meals, hydration and enough rest part of your ordinary routine. Physical activity should support your well-being, not require restrictive eating or an arbitrary target for changes to your appearance.</p>
<h2>Track useful progress</h2>
<ul><li>Record the activities you tried and whether they felt manageable.</li><li>Notice which movements you enjoy and can perform with control.</li><li>Adjust the level and duration gradually when appropriate.</li><li>Seek qualified instruction when you are unsure about an unfamiliar activity.</li></ul>
<p>Read the <a href="https://www.cdc.gov/healthy-weight-growth/physical-activity/getting-started.html">CDC guide to getting started with physical activity</a> for general guidance on beginning gradually. A sustainable home routine is built around safe, appropriate movement, realistic expectations and consistency. It should be adapted as your responsibilities and abilities change.</p>
$article$);

INSERT INTO editorial_patch (slug, body_html) VALUES ('simple-meal-prep-ideas', $article$
<p>Meal preparation means doing some of the planning, ingredient preparation or cooking in advance so that ordinary meals are easier to assemble later. It does not require making every meal for an entire week in a single session. A useful routine matches your household's schedule, food preferences, dietary requirements and available storage and cooking facilities.</p>
<h2>Start with the meals you expect to prepare</h2>
<p>Look at the days ahead and identify when there will be time to cook and when an easier meal would be useful. Choose dishes your household enjoys and ingredients that can serve more than one purpose. For example, washed and appropriately prepared vegetables might be used in a soup, a cooked side dish or another suitable meal.</p>
<p>Take note of allergies, intolerances and other food requirements before making a plan. If several people will share the prepared food, communicate about their needs and handle ingredients using appropriate safe preparation methods. Meal preparation should make it easier to meet ordinary nourishment needs, not impose unnecessary restrictions.</p>
<h2>Choose an approach that suits your kitchen</h2>
<p>One approach is to prepare complete meals in advance, such as a suitably cooked stew or a single dish that can be safely stored and reheated. Another is to prepare selected ingredients separately, so different meals can be assembled depending on what people want. The second approach may be useful when several people prefer different combinations.</p>
<p>Start with a small number of tasks instead of preparing every item at once. You could organize pantry ingredients, prepare vegetables for the next meal and make a shopping list for other dishes. Doing a few useful tasks before a busy period can be helpful even without a large batch-cooking session.</p>
<h2>Set up your ingredients and equipment</h2>
<p>Review recipes, available containers and utensils before beginning. Ensure that the refrigerator and freezer have suitable space for food that needs cold storage. Use clean, appropriate equipment and wash your hands before preparing food. Keep raw meat, poultry and seafood separate from ingredients that will not be cooked.</p>
<p>Follow the preparation and cooking instructions appropriate for the foods you use. When a safe internal temperature is needed, use a suitable food thermometer and relevant food safety guidance instead of relying only on the appearance of the food. Do not leave ingredients requiring refrigeration on the counter while you work through several unrelated tasks.</p>
<h2>Try flexible meal combinations</h2>
<p>For a grain-based meal, you might prepare a grain, appropriately cooked protein or beans, and vegetables, storing each according to its requirements. Serve the components together in a combination your household enjoys. Another approach is to prepare a soup or stew and assemble suitable accompaniments when it is time to eat.</p>
<p>A convenient breakfast preparation could involve arranging ingredients that are ready to use in the morning, keeping perishable items cold as required. For lunch, prepare a combination that travels safely in the conditions available to you. Select quantities based on the people eating, their appetites and needs, rather than assuming that one portion size suits everyone.</p>
<h2>Store prepared food safely</h2>
<p>FoodSafety.gov advises refrigerating perishable foods within two hours and within one hour when the surrounding temperature exceeds 90 degrees Fahrenheit (32 degrees Celsius). It also recommends keeping refrigerators at 40 degrees Fahrenheit (4 degrees Celsius) or colder. Use suitable shallow containers for leftovers so they can cool promptly in refrigeration.</p>
<p>Label stored food with helpful information such as the date it was prepared. Follow the storage recommendations for the particular ingredients and prepared dish, and check the appropriate storage time before eating leftovers. Preparing food in advance does not mean that every dish can safely remain refrigerated for the same number of days.</p>
<h2>Reheat and transport food appropriately</h2>
<p>If a prepared dish requires reheating, use a method suitable for the food and its container, following relevant food safety guidance. Reheat leftovers thoroughly to the appropriate safe temperature. When using a microwave, follow directions for stirring or standing where applicable, because heating may not be uniform.</p>
<p>Think about how food will be carried when it is intended for a meal away from home. If an item must remain cold, use an appropriate way to maintain cold storage. If adequate safe storage is not available, choose a suitable alternative instead of carrying perishable food for long periods under unsuitable conditions.</p>
<h2>Reduce wasted preparation</h2>
<p>Review what was eaten and what remained unused after a few days. If a prepared item was frequently left behind, consider whether the quantity was too large, the dish was inconvenient or the original plan changed. Make suitable adjustments to the next shopping and preparation list.</p>
<p>Use a flexible plan when family members change their schedules. Rather than feeling obliged to finish a prepared ingredient that is no longer safe or appropriate to use, follow food safety recommendations about discarding it. The purpose of planning is to make mealtimes easier, not to create pressure around finished portions or unused ingredients.</p>
<h2>Build a repeatable routine</h2>
<ul><li>Check what ingredients and storage space are available.</li><li>Choose meals that fit the coming days and the people eating them.</li><li>Prepare a manageable selection of complete dishes or components.</li><li>Store and label foods safely, checking the relevant storage times.</li></ul>
<p>The <a href="https://www.foodsafety.gov/keep-food-safe/4-steps-to-food-safety">FoodSafety.gov four-step food safety guidance</a> explains important principles for hygienic preparation, safe cooking and storage. With an organized kitchen and a flexible approach, meal preparation can reduce repeated work while making ordinary meals more convenient and enjoyable.</p>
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
$backupName = "articles-before-batch04-$stamp.dump"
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
