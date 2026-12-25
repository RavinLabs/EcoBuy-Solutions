# 11. Final Word report outline and layout

## 11.1 Required structure from the local IU Project Report guideline

The local IU guideline lists these components (IU International University of Applied Sciences [IU], n.d.-a):

1. Title page.
2. Table of contents.
3. List of figures and/or tables, if needed.
4. List of abbreviations, if needed.
5. Text part with introduction, main part, and conclusion.
6. Bibliography.
7. List of appendices, if needed.
8. Appendices and materials, if needed.

The local guideline describes the introduction as approximately 10–15% of the report, the main body as approximately 70–80%, and the conclusion as approximately 10–15% (IU, n.d.-a). The numerical word count or page limit is not stated in the provided task or local Project Report guideline. The task requires compliance with course word-count rules but does not state the number (IU, n.d.-b). Confirm the course-specific limit in MyCampus before finalizing.

## 11.2 Proposed chapter structure

Use no more than three heading levels. Number the chapters in the text; leave items such as the bibliography and lists unnumbered.

### Title page

Include: report title, examination type, course name/code, degree programme, submission date, student name, matriculation number, and tutor name. Use the course’s required title-page template if MyCampus provides one.

### Table of contents

Generate from Word heading styles after the report structure is stable.

### 1 Introduction and project preparation — approximately 10–15%

#### 1.1 Business scenario and problem

Describe EcoBuy, the three-developer team, the promotion-driven traffic issue, the global-access requirement, and the USD 1 one-month PoC target.

#### 1.2 Objective, scope, and method

State the PoC objective, included and excluded work, acceptance criteria, planning approach, AWS CAF use, and report structure.

### 2 Main body: design, implementation, and evaluation — approximately 70–80%

#### 2.1 AWS benefits and shared responsibility

Explain global infrastructure, elastic/serverless scaling, cost-efficiency, and responsibilities of AWS versus the customer for the chosen services.

#### 2.2 IAM and cost management

Describe the human roles and Lambda execution role, least privilege, encryption, cost inputs, budget alerts, current account Free Tier status, and cleanup strategy.

#### 2.3 Architecture and AWS CAF plan

Show the architecture diagram and request flows. Explain compute, networking, storage, monitoring, and security choices. Map the plan to Business, People, Governance, Platform, Security, and Operations.

#### 2.4 Implementation and evidence

Record each actual console or CLI step, milestones, configuration, screenshot reference, and any implementation issue. Clearly distinguish proposed configuration from completed work.

#### 2.5 Verification, cost, and reflection

Compare results with acceptance criteria. Report actual observed metrics and cost, explain deviations, and reflect on effectiveness, limitations, and resource use.

### 3 Conclusion and future anchoring — approximately 10–15%

Summarize what was built and learned, critique how the AWS services met the startup’s needs, and recommend a practical next step such as authentication, real payment-provider integration, multi-region design, deeper monitoring, or a formal security review. Mark these as future work unless actually implemented.

### Bibliography

Use APA style and sort entries alphabetically. Cite AWS documentation and IU course guidance in the body wherever claims or course requirements rely on them. APA Style recommends using the organization as author, omitting a duplicated site name, and adding retrieval dates for unarchived pages designed to change over time (American Psychological Association, 2026).

### Appendices

Follow [the appendix packaging plan](16-appendix-packaging.md). Include the architecture and request-flow figures, selected real screenshots, a short source index, actual verification outputs, and the cost estimate only where they help verify the work. Keep the complete source in the repository and avoid pasting every file into Word. Never include secrets or sensitive account information.

## 11.3 Word formatting checklist

- Use the exact MyCampus/course-specific template if one is prescribed.
- Use Word heading styles and an automatically generated table of contents.
- Use centered page numbers at the end of the page.
- Do not display a page number on the title page.
- Use Roman numerals for front matter pages where applicable; use Arabic numerals for the text. Continue Arabic numbering through appendices.
- Limit heading depth to three levels.
- Do not underline; use italics sparingly.
- Use factual, precise academic language and third-person phrasing. Avoid conversational first person and unsupported claims.
- State the final word count in the position required by the current course instructions.
- Run spelling, punctuation, and reference checks before export/submission.

## 11.4 Writing and evidence rule

Write the final report from the student's own work and observations. Use these Markdown files as project planning records, not as a substitute for implementing, evaluating, and reflecting on the PoC. Cite and paraphrase sources according to the current IU APA guidance. Do not claim that a planned task was completed.
