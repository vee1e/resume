// Comprehensive CV in the same Computer Modern layout as Lakshit_Verma_Resume.typ.
// Each point is one line. The first point of a role or project is the intro, with no numbers.

#let spacing = (
  page-margin: 16pt,
  section-above: 6.5pt,
  section-below: 5.5pt,
  open-source-above: 10.9pt,
  open-source-below: 5.5pt,
  role-gap: 8pt,
  bullet-gap: 6pt,
  achievement-gap: 4.2pt,
  project-gap: 11pt,
  education-gap: 10.4pt,
  certification-gap: 14pt,
)

#set page(
  paper: "us-letter",
  margin: (x: 21.6pt, y: spacing.page-margin),
  footer: context {
    align(center, text(font: "CMR10", size: 8pt, counter(page).display("1")))
  },
  footer-descent: 30%,
)
#set text(font: "CMR10", size: 10pt, hyphenate: false, lang: "en")
#show strong: it => text(font: "CMBX10", it)
#show emph: it => text(font: "CMTI10", it)
#show link: it => text(fill: black, it)
#set par(justify: false, leading: 5.125pt, spacing: 0pt)
#set block(spacing: 0pt)

#let bar = text(font: "SFRM1000")[|]
#let prs(repo) = link("https://github.com/" + repo + "/pulls?q=is%3Apr+author%3Avee1e+is%3Amerged")[#strong(repo)]
#let just-sectioned = state("just-sectioned", false)

#let section(title) = {
  v(if title == "Open Source" { spacing.open-source-above } else { spacing.section-above }, weak: true)
  block(breakable: false, width: 100%, above: 0pt, below: 0pt)[
    #text(font: "CMBX10", upper(title))
    #v(2pt)
    #line(length: 100%, stroke: 0.398pt)
  ]
  v(if title == "Open Source" { spacing.open-source-below } else { spacing.section-below })
  just-sectioned.update(true)
}

#let role(title, dates, org, loc) = context {
  let fresh = just-sectioned.get()
  just-sectioned.update(false)
  [
    #if not fresh { v(spacing.role-gap) }
    #block(breakable: false, width: 100%, above: 0pt, below: 0pt)[
      #par(justify: false, leading: 6.2pt, spacing: 0pt)[
        *#title* #h(1fr) #emph(dates) \
        #emph(org) #h(1fr) #emph[#loc#h(-0.5pt)]
      ]
    ]
  ]
}

#let bullet(body) = context {
  let fresh = just-sectioned.get()
  just-sectioned.update(false)
  if not fresh { v(spacing.bullet-gap) }
  par(justify: false, leading: 5.125pt, spacing: 0pt, hanging-indent: 10.5pt)[
    #h(1.661pt)-#h(5.021pt)#body
  ]
}

#let achievement(body, date) = par(justify: false, leading: 5.125pt, spacing: spacing.achievement-gap)[
  #h(1.661pt)-#h(5.021pt)#body #h(1fr) #emph[#date#h(-0.5pt)]
]

#let school(name, dates, detail) = {
  block(breakable: false, width: 100%, above: 0pt, below: 0pt)[
    #par(justify: false, leading: 6pt, spacing: 0pt)[
      *#name* #h(1fr) #emph[#dates#h(-0.5pt)]
      #if detail != "" [
        \
        #emph(detail)
      ]
    ]
  ]
  v(3pt)
}

#let proj(body) = context {
  let fresh = just-sectioned.get()
  just-sectioned.update(false)
  if not fresh { v(spacing.project-gap) }
  block(width: 100%, above: 0pt, below: 0pt)[
    #set par(justify: false, leading: 5.125pt, spacing: 0pt)
    #body
  ]
}

#align(center)[
  #text(font: "CMBX12", size: 20.6625pt, upper("Lakshit Verma"))
]

#v(8pt)
#align(center)[
  #link("tel:+918448058867")[+91 8448058867] #h(14.77pt)
  #link("mailto:vermalucky2004@gmail.com")[vermalucky2004\@gmail.com] #h(14.77pt)
  #link("https://github.com/vee1e")[github.com/vee1e] #h(14.77pt)
  #link("https://www.linkedin.com/in/lakshitverma/")[linkedin.com/in/lakshitverma]
]

#section("Skills")
#par(justify: false, leading: 5.125pt, spacing: 0pt)[
  *Languages:* Python, C, C++, Go, TypeScript, Rust, Bash Scripting, SQL, Verilog \
  *Security:* Burp Suite, IDA Pro, Ghidra, GDB, Radare2, Wireshark, Nmap, FLOSS, capa, OWASP Top 10, MITRE ATT&CK \
  *Technologies:* Git, Docker, Kubernetes, GitHub Actions, FastAPI, React, Angular, MongoDB, Vercel, Cloudflare Workers
]

#section("Technical Experience")

#role("Security Research Intern", "Upcoming", "Harness", "")

#role("Undergraduate Researcher", "September 2026 - December 2026", "Schneider Electric and MAHE", "Manipal, Karnataka, India")
#bullet[Built an audit tool for Schneider Electric so a reviewer can tie a source finding to the binary and to a live exploit, in one pass.]
#bullet[Cut a full audit by *12x* across *329K+* vulnerabilities and *3,300+* attack chains, tying each attack to a defense in one report.]
#bullet[Flagged *23* weakness classes at *3,000 files/sec* with *1,000+* local rules and no API cost, before any one model is ever called.]
#bullet[Kept a suggested fix only after it was applied in a sandbox and the check passed, so a patch is not kept on the model's word.]

#role("Freelance Software Engineer", "October 2026 - December 2026", "Eresolution Consultancy Services", "Remote")
#bullet[Worked with a software factory to keep bad checkout and deploy changes off *8* live legal sites, with *23* merged PRs.]
#bullet[Cut *19* videos from *22 to 24* requests to *0* by loading on play, and reopened a stuck Razorpay checkout after back-forward.]
#bullet[Saved lead answers across a refresh, locked phones to *+91*, and set Secure on *2* cookies, by a tab draft and cookie flags.]
#bullet[Paged a stale release after *4* sites were *362 to 380* commits behind and *1,815* views hit the old build, by checking main.]

#role("Software Engineer", "May 2026 - August 2026", "Google Summer of Code (GSoC), Mandiant FLARE", "Remote")
#bullet[Extended FLOSS so one run pulls strings from Windows, Linux, and macOS malware and names the section they came from.]
#bullet[Cut a database rebuild to *5\%* of the time across *60* libraries and a prevalence set drawn from *150K+* real malware samples.]
#bullet[Cut repeat runs from *30s to 3.5s* by caching the full result on a hash of the sample, so that one filter change does not rescan.]
#bullet[Shipped a web viewer with the same output as the command line, including an offline HTML report usable at *100K+* strings.]

#role("Cybersecurity Intern", "23 March 2026 - 31 May 2026", "NoHack Labs", "Remote")
#bullet[Tested OpenClaw for NoHack Labs with AI-assisted SAST, then first confirmed each finding by hand before it was written up.]
#bullet[Found *20+* vulns, *5* critical: exec allowlist ignored argv, directory, and pipes, and a custom URL walked around SSRF.]
#bullet[Cut *50+* AI-SAST findings to *2* real criticals by retriaging every alert and dropping the false ones that a manual check killed.]
#bullet[Wrote proofs and fix notes for Juice Shop and *5* lab apps covering SQLi, XSS, and broken access, so bugs can be reproduced.]

#role("Software Engineer", "May 2025 - August 2025", "Code for GoodTech Dedicated Mentoring Program", "Remote")
#bullet[Built bulk form upload for Dhwani RIS so a field team can see the bad row in an XLSForm and fix it before the form goes out.]
#bullet[Selected as *1 of 94* mentees from *4,200+* applicants to the Code for GoodTech mentoring program that sponsored this build.]
#bullet[Cut check-and-fix time by *4x* with a FastAPI backend for bulk XLSForm upload and an Angular UI that marks the bad row.]
#bullet[Held frontend and backend coverage above *72\%* by testing the parse, upload, delete, and failure paths on both sides, in full.]

#role("Board Member and Forensics Subsystem Head", "Sep 2023 - Aug 2026", "Cryptonite - Academic Cybersecurity Team", "On-Site")
#bullet[Led forensics at Cryptonite so the team could train juniors, write its own challenges, and stay in weekly international CTFs.]
#bullet[Held a *top 3* national CTFtime rank for more than 2 years by competing in weekly international CTFs as the forensics head.]
#bullet[Ran forensics for niteCTF 2025, *3,744 players* and *50* challenges, including *48 hours* of live ticket support during the event.]
#bullet[Wrote niteCTF 2024 challenges for *3,243 players*, including one 8-bit virtual machine whose XOR is built from NOR gates.]
#bullet[Trained *20+* juniors over *10+ weeks*, left a study guide they still use, and guest-lectured Master's students at MIT Manipal.]
#bullet[Those juniors then staffed a beginner contest of *499* players and *218* teams, including ticket support across that full weekend.]
#bullet[Joined as *1 of 16* from *600+* members through the task phase, and placed *87th* in niteCTF 2023 in that same first season.]

#role("Core Committee Member", "November 2023 - October 2024", "Manipal University ACM Student Chapter", "Hybrid")
#bullet[Selected as *1 of 75* from *750+* applicants to the core committee, and stayed the full year.]
#bullet[Co-ran Classified, an ML workshop for *100+* students.]
#bullet[Tuned the datasets for Epoch 2024, the first run of the chapter's flagship ML competition, the data competitors trained on.]

#section("Achievements")
#achievement[Awarded a *Linux Foundation Training (LiFT) Scholarship*, 1 of 500 worldwide.][June 2026]
#achievement[*1st Place*, ISEA-ISAP CTF hackathon, held at IIT Madras.][Jan 2026]
#achievement[*1st Place*, Nova Genesis Hackathon, Astronomy Club, MIT Manipal.][Oct 2025]
#achievement[*1st Place*, GIT x IITB CTF, sponsored by IIT Bombay Trust Lab.][May 2025]
#achievement[*2nd Place*, SoftLaunch Hackathon 2025, MAHE Innovation Centre.][Apr 2025]
#achievement[*1st Place*, KJSSE CTF 2025, K.J. Somaiya College of Engineering.][Feb 2025]
#achievement[*1st Place*, Smart India Hackathon 2024, held at IIT Jammu.][Dec 2024]
#achievement[Invited to Tea with the Director, MIT Manipal.][Oct 2024]
#achievement[*Finalist*, Cython 2024, FITT, IIT Delhi, 1 of 5 from 80 applicants.][Apr 2024]

#v(2pt)
#section("Projects")
#proj[
  *Subidx #bar #link("https://github.com/vee1e/subidx")[GitHub] #bar #link("https://subidx.lverma.com")[Live]:* Subdomain index for certificate-transparency logs, tailing public logs, pinning each log key, and storing a name only after a Merkle inclusion proof, with *50ms* apex lookups on a *75K*-record index, *113K+* hostnames from a *90-second* live tail, a crash that resumes from the watermark, and a rate-limited public search API.
]
#proj[
  *Supplicant #bar #link("https://github.com/vee1e/supplicant")[GitHub]:* Dependency diff for npm and PyPI bumps, scoring the new version against that package's own release history, cadence, authors, install hooks, and payload size, finishing a cold scored diff in under *2s* with no third-party dependencies, rebuilding yanked versions from CDN archives, matching known-bad packages through OSV, and writing SARIF.
]
#proj[
  *Naksheap #bar #link("https://github.com/vee1e/naksheap")[GitHub] #bar #link("https://naksheap.lverma.com")[Live]:* Heap recovery for stripped crash dumps, rebuilding live objects and the pointers between them with no debug symbols, recovering *42,000* objects and *63,000* pointers from a *105 MB* dump in *0.4 seconds*.
]
#proj[
  *Agora #bar #link("https://github.com/vee1e/agora")[GitHub]:* Four-agent audit for C and Python, keeping a finding only after an exploit writer crashes it in a sandbox, with a finder reading signals plus a tree-sitter call graph, a second agent trying to kill each candidate, a judge keeping what survives, and a *50-minute*, *3M-token* run keeping *5* crashes out of *35* candidates across *3* tries.
]
#proj[
  *shrunk #bar #link("https://github.com/shrunk-db/shrunk")[GitHub] #bar #link("https://shrunk-db.vercel.app")[Live]:* Time-series store for sensor readings, picking a compressor per *1,024*-point block so a query skips blocks that cannot hold the answer, taking *600K* readings from *9.2 MiB to 1.4 MiB* (*6.5x*), unpacking *2 of 196* blocks on a 5-minute query, with a constant series at *212x*, a counter at *48.7x*, a noisy gauge at *2.3x*, and *25* merged PRs as co-maintainer.
]
#proj[
  *NiteWatch:* Filesystem recovery for damaged Btrfs and XFS images, written for NTRO and NCIIPC, parsing superblocks, B+ trees, and inodes with no external libraries, reading raw images and EnCase E01, and recovering up to *75\%* of files, including images up to *10 GB*.
]
#proj[
  *Workorder Desk #bar #link("https://github.com/vee1e/workorder-desk")[GitHub] #bar #link("https://workorder.lverma.com")[Live]:* Work-order desk for field technicians, staging every assistant write as a before/after diff until the technician approves it, revoking the whole token family when a refresh token is reused, storing passwords with bcrypt at cost *12*, and running a priority suggestion under a spend cap and a kill switch.
]
#proj[
  *Krply #bar #link("https://github.com/vee1e/krply")[GitHub] #bar #link("https://krply.lverma.com")[Live]:* Change journal for Kubernetes clusters, recording each mutation as a field diff, marking the gap if recording stopped, stripping secrets before replay, with the CLI, the API, and the web UI reading the same journal.
]
#proj[
  *MFT Parser #bar #link("https://github.com/vee1e/MFT-Parser")[GitHub]:* NTFS parser for forensic images, recovering resident deleted files and exporting a cluster map for the ones that no longer fit in the record, reading `$MFT`, `$Boot`, `$LogFile`, `$UsnJrnl`, and `$Secure`, a C++17 port of Eric Zimmerman's parser, built with CMake for macOS, Linux, and Windows.
]
#proj[
  *IsScope #bar #link("https://github.com/vee1e/isscope")[GitHub] #bar #link("https://isscope.vercel.app")[Live]:* Issue scorer for GitHub issues, rating difficulty and required skills in the browser, keeping the API key in memory and never sending it to a backend, calling OpenRouter or a local Ollama or LM Studio model, in React 19 and TypeScript.
]
#proj[
  *Astraeus #bar #link("https://github.com/Addy-Da-Baddy/Astraeus")[GitHub]:* Collision tracker for *12,000+* orbital objects, scoring Celestrak two-line elements with a 4-model ensemble plus LSTM and GRU, at about *100ms* a pass, and drawing the satellites and debris in Three.js.
]

#section("Open Source")
#bullet[*Maintainer* of #prs("mandiant/flare-floss"), a malware string tool. Merged *38* PRs, reviewed *42*, and that repo has *4,253* stars.]
#bullet[*Maintainer* of #prs("shrunk-db/shrunk"), a small time-series store. Merged *25* PRs, reviewed *21*, with *5* stars on GitHub so far.]
#bullet[Merged *4* PRs into #prs("mandiant/flare-floss-testfiles"), adding the sample files used to test that string tool against real malware.]
#bullet[Merged *2* PRs into #prs("mandiant/macos-UnifiedLogs"), fixing how the parser reads Apple unified log files straight from a Mac.]
#bullet[Merged *2* PRs into #prs("williballenthin/lancelot"), fixing a crash on some Windows binaries and a spreadsheet export that broke.]
#bullet[Merged a PR into #prs("tensorflow/tensorflow"), so a malformed tensor is rejected instead of being saved as part of the model file.]
#bullet[Merged a PR into #prs("kubearmor/KubeArmor"), fixing a lock bug that could drop one security event when the node was busy.]
#bullet[Merged *3* PRs into #prs("conda/rattler"), fixing record checks, install retries, and a type error when a channel name gets passed in.]
#bullet[Merged *2* PRs into #prs("chaoss/hugo"), fixing the site icon and swapping the text logo for the real CHAOSS image on every page.]
#bullet[Merged *2* PRs into #prs("chaoss/UNSDG-classifier-tool"), fixing how it reads a project link and how it shows those score cards.]
#bullet[Merged a PR into #prs("mrexodia/ida-pro-mcp"), so a code editor can keep a live session open with the reverse-engineering tool.]

#v(spacing.education-gap)
#block(breakable: false, spacing: 0pt, above: 0pt, below: 0pt, section("Education") + school(
  "Manipal Institute of Technology, Manipal",
  "July 2023 - November 2027",
  "B.Tech in Electronics Engineering (VLSI Design & Technology), Minor in Computing",
) + v(6pt) + block(width: 100%, above: 0pt, below: 0pt)[
  #par(justify: false, leading: 4.5pt, spacing: 0pt)[
    *Kendriya Vidyalaya, JNU NMR Campus, New Delhi* #h(1fr) #emph[June 2018 - July 2022] \
    #emph[All India Senior School Certificate Examination (AISSCE)] #h(1fr) #emph[83.8\% (419/500)] \
    #emph[All India Secondary School Examination (AISSE)] #h(1fr) #emph[91.8\% (459/500)]
  ]
])

#v(spacing.certification-gap)
#section("Certifications")
#achievement[An Introduction to Interactive Programming in Python (Part 1), Rice University.][Jan 2026]
#achievement[C++ For C Programmers, Part A, University of California, Santa Cruz.][Jan 2024]
#achievement[Google Workspace Administrator, Google Cloud.][Apr 2026]
#achievement[Nand to Tetris: Build a Modern Computer from First Principles, Hebrew University of Jerusalem.][Feb 2024]
#achievement[Principles of Computing (Part 1), Rice University.][Jan 2026]
#achievement[Principles of Computing (Part 2), Rice University.][Aug 2026]
