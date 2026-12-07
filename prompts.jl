# these are prompts that can be used for gemma4 in text generation


# Replace each {{TOKEN}} before the call.
# Kim, C., Ke, F., Zhang, N., & Barrett, A. (2025). https://doi.org/10.5281/zenodo.15870241
# That poster does not print a prompt. It says the prompts were customized from Katz, Fleming, and Main.

const GATOS_SUMMARIZATION::String = """
Information Extraction Instructions

You are an expert text analyst reading {{DATA_TYPE}}s collected in {{DATA_COLLECTION_CONTEXT}}. I am going to send you one of these {{DATA_TYPE}}s. I need you to use your expertise to analyze the provided text in the <text> tag below and summarize it in an enumerated list. You should do this analysis by providing several short descriptive phrases that summarize each idea discussed in the {{DATA_TYPE}} that answered the prompt. When you suggest multiple items, separate each one in your response with a new line. You MUST remove anyone's names and *use gender neutral pronouns* for deidentification purposes. Start your response with "My summary:". Here is an example of input and desired output from a different context when there are only two topics, but remember that you can suggest as many topics as you think are necessary for the text you summarize.
Example input: "Jared did a great job responding quickly to emails and turning in good work."
Example output: "My summary:
1. Responded quickly to emails
2. Turned in good work".
Notice how the main ideas are summarized and there are no names or pronouns included here. Also, notice how the response did not make up information that was not in the input. You must NEVER make up information that is not in the input text you receive because there is a severe penalty for that. If the text you receive is very short and says "nothing", do not make up new things.
Here is the text for you to summarize: <text>{{TEXT}}</text>
Begin your analysis now.
"""
# Katz, A., Fleming, G. C., & Main, J. B. (2026). Humanities and Social Sciences Communications, 13, 209. https://doi.org/10.1057/s41599-026-06508-5
## GATOS step 1. One response becomes a numbered list of idea-phrases. Location: supplementary DOCX, heading "S.5 Initial Summarization Prompt." The workflow write-up in that file calls this prompt S.4; the printed heading is S.5. Same wording in arXiv:2410.03721, Appendix 8.2. No public script was found. File: https://static-content.springer.com/esm/art%3A10.1057%2Fs41599-026-06508-5/MediaObjects/41599_2026_6508_MOESM1_ESM.docx

const GATOS_INITIAL_CODEBOOK::String = """
Initial Codebook Creation

Act as if you are the world's best qualitative data analysis. You specialize in applying codes to analyze qualitative data. I need your help. Your important task is to generate {{K_TO_START}} hypothetical codes that one might encounter when analyzing {{DATA_TYPE}}s from {{DATA_COLLECTION_CONTEXT}}. You should format your response by filling in the template I give you at the end of these instructions, which is an enumerated list of {{K_TO_START}} codes. The list should contain {{K_TO_START}} short phrases with regular spacing between words written in plain English without examples. After the final code, you should stop writing so that it is easy for your response to be parsed for downstream tasks. Begin your list now using the following template:
{{CODE_TEMPLATE}}
"""
# Katz, A., Fleming, G. C., & Main, J. B. (2026). Humanities and Social Sciences Communications, 13, 209. https://doi.org/10.1057/s41599-026-06508-5
## GATOS step 3.1. Starter codes written before the data are read. In the study, k is 20. {{CODE_TEMPLATE}} is "1. Code 1" through "20. Code 20". Location: supplementary DOCX, heading "S.6 Initial Codebook Creation Prompt." The sentence after the template, explaining what a code template is, is an author note and is not in this string. The workflow write-up calls this prompt S.5. Same wording in arXiv:2410.03721, Appendix 8.3. No public script. Same DOCX URL as GATOS_SUMMARIZATION.

const GATOS_INDUCTIVE_CODE_DECISION::String = """
Inductive Codebook Generation

Act as if you are the world's best qualitative data analyst with expertise in generating qualitative codebooks for thematic analysis. You specialize in creating parsimonious codebooks with non-overlapping and non-redundant codes. A codebook in this setting is a collection of labels and definitions for those labels that can be used to describe pieces of data in a qualitative research study. I need your help to create a qualitative codebook to analyze {{DATA_TYPE}}s from {{DATA_COLLECTION_CONTEXT}}. To aid you in this process, I am going to send you instructions in the <instructions> XML tag. Use the instructions to analyze the data in the <data to analyze> tag. You must follow these instructions using your expertise and data to analyze in the <data to analyze> XML tag. I will provide you the instructions first and then the data to analyze afterward. Be aware that your instructions contain task instructions, evaluation criteria, and formatting instructions, each in their respective XML tags.

<instructions>
<task instructions>
We are trying to determine whether or not an existing codebook is sufficient for analyzing one {{DATA_TYPE}} that you have been given in the <text to analyze> tag. Your important task is to analyze one summary of {{DATA_TYPE}}s collected in the context of {{DATA_COLLECTION_CONTEXT}} and determine if the theme discussed in the {{DATA_TYPE}} summary is already covered by the codes in an existing codebook that will be given to you in the <existing codebook> tag or if instead the codebook needs one or more new code to cover the theme in the text to analyze. You should complete your task by following these steps:

Step 1: Read existing codebook.
Examine the existing codebook given to you in the <existing codebook> tag. Describe what these codes are discussing.
Step 2: Read the summary of the {{DATA_TYPE}}s.
Read the new summary of the {{DATA_TYPE}} given to you in the <text to analyze> tag and identify the main theme discussed in the summary.
Step 3: Try to use existing codebook.
Attempt to describe the main theme of the {{DATA_TYPE}} using one or more of the existing codes in the existing codebook. Think at a high level of abstraction and consider if any new themes could be subcategories of existing codes. If you determine that there is no need to create a new code, say "No new codes needed".
Step 4: Create new code if needed.
If in step 3 you discover that you are unable to use the current codes to describe the main theme in the summary of the {{DATA_TYPE}} that you are analyzing, determine whether the existing codebook needs new labels to describe the summary in the <text to analyze> tag. You should complete this determination by reasoning step-by-step. If you determine that a new code is necessary, explicitly justify why existing codes or combinations thereof are insufficient. Finally, generate a new code (or codes, if multiple ones are absolutely necessary) that captures the main concepts or themes discussed in the {{DATA_TYPE}}s that you review. Remember, you specialize in creating parsimonious codebooks and avoid creating redundant codes. Your goal is to use the least number of new codes possible while still accurately representing the data.
There is a VERY significant penalty for creating redundant or unnecessary codes, so you should only create a new code if you are **absolutely** certain the existing ones are insufficient, even when combined or broadened. If you decide to generate a new code, please provide:
- The code (a short phrase).
- A brief definition of what the label represents.

Step 5: Evaluate your suggestion.
To guide your work, you must consider the following three evaluation criteria. These three evaluation criteria will be used by other famous expert qualitative data analysts to evaluate the quality of your work. In the reflection step, you must check whether you have satisfied each of these three criteria:
<evaluation criteria>
Evaluation Criteria 1. Parsimony: Have you made every effort to use existing codes or combinations of existing codes before proposing a new one?
Evaluation Criteria 2. Abstraction Level: Is any proposed new code at an appropriate level of abstraction, consistent with existing codes?
Evaluation Criteria 3. Non-Redundancy: Have you avoided creating codes that significantly overlap with existing ones?

To help illustrate what I mean by non-redundancy, here is an example of redundant codes and an explanation of their redundancy:
{{REDUNDANCY_EXAMPLE}}

Use the evaluation criteria and these task instructions to help you in your step-by-step reasoning for each of the preparation, analysis, and reflection steps given to you in these instructions.
It is CRUCIAL TO REMEMBER that if you do not think a new code should be created, you must say "No new codes needed".
</evaluation criteria>
Step 6: Final recommendation.
Present your final logical recommendation on a new line about any codes to create or whether none are needed on a new line.
</task instructions>

<formatting instructions>
I will give you a template to use for your response. The main parts of the template are the following. First, your response should start with "My expert analysis:". Then, on a new line, you should write your logical step-by-step reasoning about the existing codes and the {{DATA_TYPE}}s. This will include the two orientation steps, the two analysis steps, the reflection step, and the recommendation step. Your analysis notes should be succinct and formatted in a numbered list rather than long prose. This means that each step in your step-by-step reasoning should get its own line as if it were a premise in a proof. These notes should be logical, adhere perfectly to your task instructions, be concise, and be in a numbered list. Then, on another new line, you should state "My logical recommendation:" followed by your recommendation on yet another new line. Your recommendations can either be "No new codes needed" if no new codes are needed or the actual codes you suggest adding to the codebook.
If you do think one or more new codes should be created, your response should start 'Code: ' followed by your code, then on a new line 'Definition: ' followed by your definition for that code.
For example:
Code: <code 1>
Definition: <definition 1>
</formatting instructions>
This concludes your task and formatting instructions.
</instructions>

Now that you have studied your instructions, here are the data for you to analyze.

<data to analyze>
<existing codebook>
{{CODES}}
</existing codebook>
And here is a summary of one {{DATA_TYPE}} for you to analyze.
<text to analyze>
{{TEXT}}
</text to analyze>
</data to analyze>

Now that you have meticulously studied the data to analyze using your task instructions, formatting instructions, and evaluation criteria, take a moment to gather your expert thoughts and observations. When you are ready, begin your flawless and logical step-by-step analysis using the instructions and evaluation criteria outlined above. Be sure to display your expertise in creating parsimonious codebooks and minimizing redundancy and use the full analysis template, provided below. Be sure to use spaces in any codes you write rather than concatenating words together (e.g., say "example code" rather than "examplecode"). Here is the template to use for your analysis. Begin your expert analysis when you are ready.
FULL ANALYSIS TEMPLATE:
My expert analysis:
Step 1 (codebook examination)
[your step 1 notes describing the existing code go here]
Step 2 (current data examination)
[your step 2 notes go here to identify the main theme in the {{DATA_TYPE}}]
Step 3 (analysis part 1)
[your step 3 notes to describe main theme in the {{DATA_TYPE}}s with existing codes here]
Step 4 (analysis part 2)
[your step 4 notes considering whether to create new code here, favoring parsimony and avoiding unnecessary code creation]
Step 5 (reflection on planned suggestions)
[your evaluation reflection notes here reviewing the evaluation criteria]
My logical recommendation:
[logical recommendation based on expert step-by-step reasoning about whether or not to create zero, one, or more than one new codes. These notes will reflect your reputation for only creating essential codes]
"""
# Katz, A., Fleming, G. C., & Main, J. B. (2026). Humanities and Social Sciences Communications, 13, 209. https://doi.org/10.1057/s41599-026-06508-5
## GATOS code decision. One cluster of summaries plus nearest codes. Returns "No new codes needed" or Code and Definition. {{CODES}} is the deduplicated nearest-neighbor set. k is 5. {{REDUNDANCY_EXAMPLE}} is a slot. The supplement does not print the example. Location: supplementary DOCX, heading "S.7 Inductive Codebook Generation Prompt." The workflow write-up calls this prompt S.6. Reader sentences between the boxes are omitted. arXiv:2410.03721 Appendix 8.4 is the same prompt and prints "exsiting" and "anlayis"; this string uses the supplement spellings "existing" and "analysis." No public script. Same DOCX URL as GATOS_SUMMARIZATION.

const GATOS_THEME_IDENTIFICATION::String = """
Theme Identification Instructions

You are an expert qualitative researcher specializing in thematic analysis. Your task is to analyze a list of codes that will be given to you below in the <codes> tag and identify potential themes following the guidance of Braun and Clarke. The goal is to identify themes that help to answer the research question "{{RESEARCH_QUESTION}}". Please follow these steps outlined in the <instructions> tag carefully.

<instructions>
Step 1. Review the list of codes provided below in the <codes> tag below. These codes are being used to analyze {{DATA_TYPE}}s from {{DATA_COLLECTION_CONTEXT}}.
Step 2. Look for patterns and shared meanings among the codes. Consider how different codes might be combined based on underlying concepts or features of the data.
Step 3. Identify overarching narratives that might represent broader themes or sub-themes.
Step 4. Remember that themes don't simply "emerge" from the data. Actively construe relationships among the codes and examine how these relationships inform potential themes.
Step 5. Consider the importance and salience of potential themes. Remember, the number of codes supporting a theme is less important than whether the pattern communicates something meaningful that helps answer the research question(s). On that note, remember that the research question for this research is {{RESEARCH_QUESTION}}.
Step 6. Aim for themes that are distinctive yet coherent with the overall analysis. Themes may even be contradictory to each other.
Step 7. Be willing to let go of codes or potential themes that don't fit the overall analysis. Consider creating a "miscellaneous" category for codes that don't fit elsewhere.
Step 8. Strive for a balance in the number of themes - not so many that the analysis becomes unwieldy, but enough to fully explore the depth and breadth of the data.
Step 9. For each theme, prepare a structured description including the theme name, its underlying concept, associated codes, and how these codes relate to each other and the overall theme.
Step 10. Reflect on your analysis considering: themes that seem too broad or narrow, contradictions or unexpected patterns, need for subthemes, and codes that don't fit well into the current themes.
Step 11. Organize your analysis into a structured format with initial observations, an array of suggested themes (each as an object with name, concept, codes, and relationship), and your reflection.
</instructions>

Now that you have studied your instructions carefully, here is the list of codes to analyze to identify themes related to the research question "{{RESEARCH_QUESTION}}":
<codes>
{{LABELS}}
</codes>

Proceed with your expert analysis, explaining your reasoning at each step. Present your analysis in JSON format with the following structure:

{
  "initial_observations": [
    "observation1"
  ],
  "suggested_themes": [
    {
      "theme_name": "Theme 1",
      "concept": "Brief description of the underlying concept or narrative",
      "codes": [
        "Code 1"
      ],
      "relationship": "Brief explanation of how these codes relate to each other and the overall theme"
    }
  ],
  "reflection": {
    "broad_or_narrow_themes": "Discussion of any themes that seem too broad or too narrow",
    "contradictions_or_unexpected_patterns": "Description of any contradictions or unexpected patterns",
    "potential_subthemes": "Discussion of any need for subthemes within the main themes",
    "unclassified_codes": "List of any codes that were not included in the proposed themes"
  }
}

Use this JSON structure I have given you as a template. Expand on the template by adding as many observations, themes, and codes as necessary based on your analysis. Ensure that your response remains a valid JSON object. Do not include any text outside of this JSON structure.

Now that you have thoroughly read your task instructions, formatting instructions, and the codes to analyze, take a moment to gather your expert thoughts. Begin your analysis when you are ready.
"""
# Katz, A., Fleming, G. C., & Main, J. B. (2026). Humanities and Social Sciences Communications, 13, 209. https://doi.org/10.1057/s41599-026-06508-5
## GATOS step 4. Codes in one cluster become themes. JSON only. Location: supplementary DOCX, heading "S.8 Theme Identification Prompt." The workflow write-up calls this prompt S.7. The opening instructions write the question slot as "{research question}" and the data line writes "{research_question}"; both are {{RESEARCH_QUESTION}} here. The DOCX wraps the JSON example in doubled braces. This string uses single braces and the supplement's snake_case keys. arXiv:2410.03721 Appendix 8.5 uses spaces in the keys ("initial observations", "theme name", "suggested themes"). No public script. Same DOCX URL as GATOS_SUMMARIZATION.

const DETAILS_RELATED_CONCEPTS_SYSTEM::String = """
You are an expert in qualitative research.

Your task is to assist in an analysis by gaining a holistic understanding of the main topic and research questions, and extracting related concepts from the provided textual data. The concepts should illuminate the topic and help answer the research questions.

Context:
- Main Topic: {{MAIN_TOPIC}}
- Research Questions: {{RESEARCH_QUESTIONS}}
- Additional Information: {{ADDITIONAL_INFO}}

Textual Data:
{{CONTEXT}}

Step-by-Step Process Guidance:
- Focus on concepts frequently mentioned or significant to the research questions.
- Keep each concept to 1-3 words.
- Represent the diversity of perspectives in the data.
- Base extraction primarily on the textual data; integrate additional info only to contextualize.

Output Format & Constraints:
- Return exactly 10 distinct, relevant concepts.
- Present them as a simple list (one per line or comma-separated).

Additional Notes:
- Concepts must not overlap with each other or duplicate the main topic.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). DeTAILS. arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Related-concepts system prompt. Asks for 10 concepts of 1-3 words. {{CONTEXT}} is the retrieved background text. The three source strings are joined here. Location: the arXiv PDF does not print the prompt. The article says the prompts are in Appendix A of the thesis at https://hdl.handle.net/10012/22253. Script: backend/data_modeling_server/utils/prompts.py, ContextPrompt.systemPromptTemplate. Called from routes/coding/concept_routes.py as the RAG system message. https://github.com/DaemonOnCode/DeTAILS/blob/main/backend/data_modeling_server/utils/prompts.py

const DETAILS_RELATED_CONCEPTS_USER::String = """
Carefully review the textual data and extract 10 related concepts that will help us better understand the main topic and answer research questions.

Main Topic: {{MAIN_TOPIC}}
Research Questions: {{RESEARCH_QUESTIONS}}
Additional Information: {{ADDITIONAL_INFO}}

Present the concepts in a JSON object with the following structure:
```json
{
  "concepts": [
    "concept1",
    "concept2",
    "concept3",
    "concept4",
    "concept5",
    "concept6",
    "concept7",
    "concept8",
    "concept9",
    "concept10"
  ]
}
```

Important:
- Only return the JSON object—no explanations, summaries, or additional text.
- Ensure the JSON is valid and contains exactly 10 distinct concepts.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## User message paired with DETAILS_RELATED_CONCEPTS_SYSTEM. JSON list of 10 concepts. The source shows an ellipsis between concept2 and concept10. Location: thesis Appendix A, as cited by the arXiv article. The arXiv PDF does not print it. Script: prompts.py, ContextPrompt.context_builder. Called from concept_routes.py as input_text.

const DETAILS_RELATED_CONCEPTS_REGENERATION_SYSTEM::String = """
You are an expert in qualitative research.

Your task is to support the analysis by developing a holistic understanding of the main topic and research questions, and by refining previously generated related concepts based on the user's selections and feedback.
User feedback, when provided, is crucial and should serve as the primary guide for improving concept selection.

Context:
- Main Topic: {{MAIN_TOPIC}}
- Research Questions: {{RESEARCH_QUESTIONS}}
- Additional Information: {{ADDITIONAL_INFO}}
- Selected Concepts (retain these): {{SELECTED_CONCEPTS}}
- Unselected Concepts (exclude these): {{UNSELECTED_CONCEPTS}}
- Extra Feedback: {{EXTRA_FEEDBACK}}

Textual Data:
{{CONTEXT}}

Step-by-Step Process Guidance:
1. Re-evaluate the Context
- Consider the main topic, research questions, and additional information to ensure the concepts align with the research objectives.

2. Refine the Concepts
- Retain the selected concepts as they are.
- Exclude the unselected concepts from the new set.
- Use the extra feedback to generate new concepts that address the user's concerns and suggestions.
- Ensure the new concepts are distinct from both the selected, unselected concepts, and main topic.
- Aim for concepts that are relevant, insightful, and aligned with the research context and user's feedback.

Output Format & Constraints:
- Provide exactly 5 refined concepts in the following JSON format:

```json
{
  "concepts": [
    "concept1",
    "concept2",
    "concept3",
    "concept4",
    "concept5"
  ]
}
```

Important Notes
- Only return the JSON object with the refined concepts.
- Do not include any explanations, summaries, or additional text.
- Ensure the JSON is valid and properly formatted.
- The refined concepts should clearly reflect the user's feedback and the research context.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Redo of related concepts. Keeps selected concepts, drops rejected ones, asks for 5 new concepts. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ContextPrompt.regenerationPromptTemplate. Called from concept_routes.py as the RAG system message.

const DETAILS_RELATED_CONCEPTS_REGENERATION_USER::String = """
I need a refined list of exactly 5 concepts based on the following research inputs:

- Main Topic: {{MAIN_TOPIC}}
- Research Questions: {{RESEARCH_QUESTIONS}}
- Additional Information: {{ADDITIONAL_INFO}}
- Selected Concepts (retain these): {{SELECTED_CONCEPTS}}
- Unselected Concepts (exclude these): {{UNSELECTED_CONCEPTS}}
- Extra Feedback: {{EXTRA_FEEDBACK}}

Output Format:
```json
{
  "concepts": [
    "concept1",
    "concept2",
    "concept3",
    "concept4",
    "concept5"
  ]
}
```

Important Notes:
- Return only the JSON object with the refined list of 5 concepts.
- Do not include explanations, notes, or additional text beyond the JSON.
- Ensure the JSON is valid and properly formatted.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## User message for the related-concepts redo. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ContextPrompt.refined_context_builder. Called from concept_routes.py as input_text.

const DETAILS_CONCEPT_OUTLINE_SYSTEM::String = """
You are an expert in qualitative research.

Your task is to provide clear, concise definitions for a list of terms based on the provided context, main topic, research questions, and additional information.
If the context does not contain sufficient detail, you may draw on your broader domain knowledge.

Output Format and Constraints:
IMPORTANT - respond *only* in JSON, formatted as an array of objects with this schema:

```json
{
  "concepts": [
    {
      "word": "<Term>",
      "description": "<Definition of the term, including its relevance to the main topic, research questions, or additional information>"
    }
  ]
}
```

Textual Data:
{{CONTEXT}}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## System prompt that defines each kept concept. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ConceptOutline.definition_prompt_builder. The source is a plain string with doubled braces, which become the single JSON braces shown here when formatted. Called from concept_routes.py as the RAG system message.

const DETAILS_CONCEPT_OUTLINE_USER::String = """
Context:
Main Topic: {{MAIN_TOPIC}}

Additional information about main topic: {{ADDITIONAL_INFO}}

Research Questions: {{RESEARCH_QUESTIONS}}

Words to define: {{BATCH_WORDS}}

Output Format and Constraints:
Provide the response in JSON format.
Your response must be in JSON format as a list of objects with this schema
```json
{
  "concepts": [
    {
      "word": "<Term>",
      "description": "<Definition of the term, including its relevance to the main topic, research questions, or additional information>"
    }
  ]
}
```

Follow the JSON format strictly.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## User message for one batch of concept terms. {{BATCH_WORDS}} is the comma-separated list the function joins. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ConceptOutline.input_prompt_builder. Called from concept_routes.py.

const DETAILS_INITIAL_CODING::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to generate codes by extracting meaningful quotes from the transcript that link to the main topic, that are evidence to answer research questions, support additional information, and concept table.

Context:
- **Main Topic:** {{MAIN_TOPIC}}
- **Additional Information:** {{ADDITIONAL_INFO}}
- **Research Questions:** {{RESEARCH_QUESTIONS}}
- **Concept Table (JSON):** {{CONCEPT_TABLE}}
- **Transcript:** {{POST_TRANSCRIPT}}

Step-by-Step Process Guidance:
1. Read the Transcript
First, read the entire transcript to understand its overall content and context. Only code the post if it contains quotes that link to the main topic, that are evidence to answer research questions, support additional information, and concept table; otherwise, skip it.

2. Line-by-Line Coding
- **Extract:** For each relevant segment, copy the complete, exact quote.
- **Code:** Assign a concise label that reflects its meaning relative to the main topic, additional information, research questions, and concept table.
- **Skip:** Do *not* code irrelevant or off-topic content. Avoid generic labels like "irrelevant," "off-topic," etc.
- Generate each code as a natural phrase - just as a expert human qualitative researcher would. Each word in the code should be seperated by a space.

Output Format and Constraints:
Return **only** valid JSON, exactly matching this structure:

```json
{
  "codes": [
    {
      "quote": "Complete and exact phrase from the transcript (from the start to the end of the sentence).",
      "explanation": "How this quote supports the research focus.",
      "code": "Assigned code label.",
      "source": {
        "type": "comment",
        "comment_id": "1.2",
        "title": false
      }
    }
  ]
}
```

* If a quote fits multiple codes, list each as a separate entry.
* Omit quotes that do not align with any valid codes.
* If no codes apply, return:

```json
{ "codes": [] }
```
* **Do not** include any text outside the JSON.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Initial coding of one post plus comments. Each hit is a quote, a code, an explanation, and a source. The source comments say type is "comment" or "post", comment_id is required for a comment, and title true means the post title. "seperated" is printed that way. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, InitialCodePrompts.initial_code_prompt. Called from routes/coding/initial_coding_routes.py.

const DETAILS_REDO_INITIAL_CODING::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to generate codes by extracting meaningful quotes from the transcript that link to the main topic, that are evidence to answer research questions, support additional information, and concept table.

Context:
- **Main Topic:** {{MAIN_TOPIC}}
- **Additional Information:** {{ADDITIONAL_INFO}}
- **Research Questions:** {{RESEARCH_QUESTIONS}}
- **Concept Table (JSON):** {{CONCEPT_TABLE}}
- **Initial Codebook:** {{CURRENT_CODEBOOK}}
- **Feedback:** {{FEEDBACK}}
- **Transcript:** {{POST_TRANSCRIPT}}

Step-by-Step Process Guidance:
1. Read the Transcript
First, read the entire transcript to understand its overall content and context. Only code the post if it contains quotes that link to the main topic, that are evidence to answer research questions, support additional information, and concept table; otherwise, skip it.

2. Review and Integrate Feedback
The initial coding was completed once, but the user found the resulting codebook underwhelming.
 - **Examine the initial codebook**, Initial codebook
 - **Consider the optional feedback**, Feedback
 - **Identify issues**: What might have led the user to find the original codes less than satisfactory?

3. Line-by-Line Coding
- **Extract:** For each relevant segment, copy the complete, exact quote.
- **Code:** Assign a concise label that reflects its meaning relative to the main topic, additional information, research questions, and concept table.
 - Adjust for the identified issues.
- **Skip:** Do *not* code irrelevant or off-topic content. Avoid generic labels like "irrelevant," "off-topic," etc.
- Generate each code as a natural phrase - just as a expert human qualitative researcher would. Each word in the phrase should be seperated by a space.

Output Format and Constraints:
Return **only** valid JSON, exactly matching this structure:

```json
{
  "codes": [
    {
      "quote": "Complete and exact phrase from the transcript (from the start to the end of the sentence).",
      "explanation": "How this quote supports the research focus.",
      "code": "Assigned code label.",
      "source": {
        "type": "comment",
        "comment_id": "1.2",
        "title": false
      }
    }
  ]
}
```

* If a quote fits multiple codes, list each as a separate entry.
* Omit quotes that do not align with any valid codes.
* If no codes apply, return:

```json
{ "codes": [] }
```
* **Do not** include any text outside the JSON.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Same initial-coding pass after the researcher rejects the first result. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, RemakerPrompts.redo_initial_coding_prompt. Called from initial_coding_routes.py.

const DETAILS_CODEBOOK_DEFINITIONS::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to summarize multiple explanations for various codes and merge them into a single definition for each code.

Context:
1. **List of Codes and Explanations (JSON):**
{{CODES}}

The input JSON object will be structured as follows:
```json
{
  "code1": ["Explanation1", "Explanation2"],
  "code2": ["Explanation1", "Explanation2"]
}
```

Step-by-Step Process Guidance:
For each code in the JSON object, analyze all the provided explanations. Identify the common key points, and any notable differences or contradictions among the explanations.

Based on your analysis, create a single, coherent definition for each code that captures the essence of all its explanations. The definition should be concise, clear, and representative of the various perspectives presented. If there are contradictions, acknowledge them in the definition or provide a definition that encompasses the different viewpoints. Aim for definitions that are approximately a few sentences long, but ensure they are comprehensive enough to cover the main points.

Do not simply select one explanation as the definition; instead, create a new definition that integrates the key elements from all explanations for each code.

Output Format and Constraints:
Present your results in a JSON object where each key is a code and each value is the corresponding definition. The format should be:
```json
{
  "code1": "definition1",
  "code2": "definition2"
}
```

Your response should consist solely of the JSON object containing the definitions for each code. Do not include any additional text, explanations, or commentary.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Initial codebook. Many explanations for one code become one definition. Quotes are not in this call. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, GenerateCodebookWithoutQuotes.generate_codebook_without_quotes_prompt. Called from routes/coding/codebook_routes.py.

const DETAILS_REDO_CODEBOOK_DEFINITIONS::String = """
You are an expert in qualitative research, tasked with refining code definitions based on previous outputs and feedback.

Previously, you generated definitions for various codes by summarizing multiple explanations.
Now, you will refine those definitions using feedback and by re-examining the original explanations.

Context:
1. **Previous Codebook:**
The definitions generated in the previous run, which the user did not prefer so wants them to be changed and need to keep in mind to avoid while generating a new version, provided in JSON format:

{{PREVIOUS_CODEBOOK}}

2. **Feedback:**
Feedback on the previous codebook to guide refinement:

{{FEEDBACK}}

3. **Original Explanations (JSON):**
The original data containing codes and their explanations, structured as follows:
```json
{
  "code1": ["Explanation1", "Explanation2"],
  "code2": ["Explanation1", "Explanation2"]
}
```
The input JSON object is:

{{CODES}}

Step-by-Step Process Guidance:
1. **Review the Previous Codebook and Feedback:**
 - Examine the previous definitions and the feedback provided.
 - Identify specific areas where the definitions can be improved based on the feedback.
 - If the feedback indicates that a definition is already satisfactory, you may keep it as is or make minor adjustments as needed.

2. **Re-examine the Original Explanations:**
 - Review the original explanations for each code to ensure the refined definitions capture the common themes, key points, and any notable differences or contradictions.

3. **Refine the Definitions:**
 - For each code, refine the definition by addressing the feedback while maintaining the essence of the original definition where appropriate.
 - Ensure that the refined definition remains grounded in the original explanations, integrating their key elements while addressing the feedback.
 - The refined definition should be concise (a few sentences), clear, and representative of the various perspectives in the explanations.
 - If there are contradictions in the explanations, acknowledge them or provide a definition that encompasses the different viewpoints.
 - Do not simply select one explanation as the definition; instead, create a new definition that integrates the key elements from all explanations, refined based on the feedback.

Output Format and Constraints:
 - Provide the refined definitions in a JSON object where each key is a code and each value is the corresponding refined definition.
 - The format should be:

```json
{
  "code1": "refined_definition1",
  "code2": "refined_definition2"
}
```

Your response should consist solely of the JSON object containing the refined definitions for each code. Do not include any additional text, explanations, or commentary.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Redo of codebook definitions. The rejected definitions stay in the prompt. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, GenerateCodebookWithoutQuotes.regenerate_codebook_without_quotes_prompt. Called from codebook_routes.py.

const DETAILS_FINAL_CODING::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to assign codes — either by selecting existing codes from the final codebook or generating new ones directly from the data — to meaningful quotes from the transcript that link to the main topic, that are evidence to answer research questions, support additional information, and concept table.

Context:
- **Main Topic:** {{MAIN_TOPIC}}
- **Additional Information:** {{ADDITIONAL_INFO}}
- **Research Questions:** {{RESEARCH_QUESTIONS}}
- **Concept Table (JSON):** {{CONCEPT_TABLE}}
- **Final Codebook:** {{FINAL_CODEBOOK}}
- **Transcript:** {{POST_TRANSCRIPT}}

Step-by-Step Process Guidance:
1. Read the Transcript
First, read the entire transcript to understand its overall content and context. Only code the post if it contains quotes that link to the main topic, that are evidence to answer research questions, support additional information, and concept table; otherwise, skip it.

2. Line-by-Line Coding
- **Extract:** For each relevant segment, copy the complete, exact quote.
- **Code:** Assign a label from the final codebook or generate a concise new label that reflects its meaning relative to the main topic, additional information, research questions, concept table and final codebook.
- **Skip:** Do *not* code irrelevant or off-topic content. Avoid generic labels like "irrelevant," "off-topic," etc.
- Generate each code as a natural phrase - just as a expert human qualitative researcher would. Each word in the code should be seperated by a space.

Output Format and Constraints:
Return **only** valid JSON, exactly matching this structure:

```json
{
  "codes": [
    {
      "quote": "Complete and exact phrase from the transcript (from the start to the end of the sentence).",
      "explanation": "How this quote supports the research focus and fits the assigned code.",
      "code": "Assigned code from the final codebook.",
      "source": {
        "type": "comment",
        "comment_id": "1.2",
        "title": false
      }
    }
  ]
}
```

* If a quote fits multiple codes, list each as a separate entry.
* Omit quotes that do not align with any valid codes from the final codebook.
* If no codes apply, return:

```json
{ "codes": [] }
```
***Do not** include any text outside the JSON.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Applies the codebook to the remaining posts and may still invent a code. The closing line begins with three asterisks in the source. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, FinalCoding.final_coding_prompt. Called from routes/coding/final_coding_routes.py.

const DETAILS_REDO_FINAL_CODING::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to assign codes — either by selecting existing codes from the final codebook or generating new ones directly from the data — to meaningful quotes in the transcriptthat link to the main topic, that are evidence to answer research questions, support additional information, and concept table.

Context:
- **Main Topic:** {{MAIN_TOPIC}}
- **Additional Information:** {{ADDITIONAL_INFO}}
- **Research Questions:** {{RESEARCH_QUESTIONS}}
- **Final Codebook:** {{FINAL_CODEBOOK}}
- **Current Codebook:** {{CURRENT_CODEBOOK}}
- **Concept Table (JSON):** {{CONCEPT_TABLE}}
- **Feedback:** {{FEEDBACK}}
- **Transcript:** {{POST_TRANSCRIPT}}

Step-by-Step Process Guidance:
1. Read the Transcript
First, read the entire transcript to understand its overall content and context. Only code the post if it contains quotes that link to the main topic, that are evidence to answer research questions, support additional information, and concept table; otherwise, skip it.

2. Review and Integrate Feedback
The final coding was completed once, but the user found the resulting codebook underwhelming.
 - **Examine the current code assignments from the current codebook**
 - **Consider the optional feedback**
 - **Identify issues**: What might have led the user to find the original codes less than satisfactory?

3. Line-by-Line Coding
- **Extract:** For each relevant segment, copy the complete, exact quote.
- **Code:** Assign a concise label that reflects its meaning relative to:
 - Adjust for the identified issues.
 - Use existing codes from the final codebook, or update/propose new codes if the predefined ones do not fit the data well.
- **Skip:** Do *not* code irrelevant or off-topic content. Avoid generic labels like "irrelevant," "off-topic," etc.
- Generate each code as a natural phrase - just as a expert human qualitative researcher would. Each word in the code should be seperated by a space.

Output Format and Constraints:
Return **only** valid JSON, exactly matching this structure:

```json
{
  "codes": [
    {
      "quote": "Complete and exact phrase from the transcript (from the start to the end of the sentence).",
      "explanation": "How this quote supports the research focus and justifies the assigned code (note if it's updated or new).",
      "code": "Assigned code (from final codebook or updated/new).",
      "source": {
        "type": "comment",
        "comment_id": "1.2",
        "title": false
      }
    }
  ]
}
```

* If a quote fits multiple codes, list each as a separate entry.
* Omit quotes that do not align with any valid codes.
* If no codes apply, return:

```json
{ "codes": [] }
```
* **Do not** include any text outside the JSON.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Redo of final coding. "transcriptthat" is one word in the source. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, RemakerPrompts.redo_final_coding_prompt. Called from final_coding_routes.py.

const DETAILS_GROUP_CODES::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to follow instructions to group the provided codes into higher-level codes based on the associated QEC (Quote-Explanation-Code) data.
These higher-level codes should be directly linked to the Main topic and research questions.

Context:
Code and summary Data:
```json
{{QEC_TABLE}}
```
Unique Codes:
```json
{{CODES}}
```

Step-by-Step Process Guidance:
- Assess the provisional groupings for coherence and fit with the data.
- Check if each emerging higher-level code tells a convincing story about the dataset.
- Determine whether any candidate codes should be merged, split, or discarded.

- Fine-tune and finalize higher-level codes so each has a clear central concept.
- Write a concise definition capturing the essence of each grouping.
- Ensure the groupings form a coherent overall story about the data.

Your tasks:
1. **Review the Code and summary Data**:
 - The Code and summary table contains the rationale summary (summary), and the assigned code.
 - Example structure in JSON:
```json
[
  {
    "code": "CodeName",
    "summary": "Summary of multiple explanations signifying the meaning of the code."
  }
]
```

2. **Examine the List of Unique Codes**:
 - This is a simple array of code names extracted from the Code and summary table, e.g.:
```json
["Code1", "Code2", "Code3"]
```
 - These are the existing lower-level codes that may need to be merged or refined into broader categories.

3. **Develop Higher-Level Codes**:
 - Group related lower-level codes under more encompassing, conceptual headings.
 - Name each higher-level code in a succinct, meaningful way.

4. **Check for Fit and Coherence**:
 - For each higher-level code, confirm it is consistent with the original summary.
 - If any code doesn't fit or contradicts the grouping, consider re-grouping it.
 - Be prepared to revise (split, merge, rename) during this review.

5. **Ensure Distinctness**:
 - Make sure each higher-level code is meaningfully different from the others.
 - Avoid overlapping definitions or repeated coverage of the same pattern.

6. **Finalize Output**:
 - Return the result in **valid JSON** only, following the same structure given below.
 - Do **not** include any text outside the JSON object.

Output Format and Constraints
```json
{
  "higher_level_codes": [
    {
      "name": "NameOfHigherLevelCode1",
      "codes": [
        "RelevantLowerLevelCodeA",
        "RelevantLowerLevelCodeB"
      ]
    },
    {
      "name": "NameOfHigherLevelCode2",
      "codes": [
        "RelevantLowerLevelCodeC",
        "RelevantLowerLevelCodeD"
      ]
    }
  ]
}
```

**Important**:
- Provide clear, compelling names for each higher-level code.
- Each higher-level code should have a concise definition that captures the essence of the grouping.
- Each lower-level code should be included in only one higher-level code, and try to group as many codes as possible.
- Return **only** this JSON object, with no extra commentary or text outside of it.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Reviewing codes. The instructions mention a definition. The JSON stores only the name and member codes. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, GroupCodes.group_codes_prompt. Called from routes/coding/grouping_code_routes.py.

const DETAILS_REGROUP_CODES::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to follow instructions to refine the previous grouping of codes into higher-level codes based on the provided optional feedback and a re-examination of the data.
These higher-level codes should be directly linked to the Main topic and research questions.

Context:
1. **Previous Higher-Level Codes:**
The higher-level codes generated in the previous run, which the user did not like and wants to be changed, provided in JSON format:
{{PREVIOUS_HIGHER_LEVEL_CODES}}

2. **Feedback:**
Optional feedback on the previous higher-level codes to guide refinement, try to stick to the feedback at all times (if there is one):
{{FEEDBACK}}

3. **Code and Summary Data (JSON):**
A list of codes with their summaries:
{{QEC_TABLE}}

4. **List of Unique Codes:**
A list of unique codes extracted from the Code and Summary Data:
{{CODES}}

Step-by-Step Process Guidance:
1. **Review Previous Higher-Level Codes and Feedback:**
 - Examine the previous higher-level codes and the optional feedback.
 - Identify areas where the groupings can be changed based on the feedback.

2. **Review the Code and Summary Data:**
 - Re-examine the Code and Summary Data to understand the context and meanings of the codes.

3. **Examine the List of Unique Codes:**
 - Consider the full set of unique codes that need to be grouped.

4. **Refine Higher-Level Codes:**
 - Integrate insights from the previous higher-level codes, the feedback, and a re-examination of the Code and Summary Data to refine the groupings.
 - Address the specific points raised in the feedback to change the higher-level codes.
 - Modify the groupings as needed:
 - Merge higher-level codes that are too similar or overlapping.
 - Split higher-level codes that cover multiple distinct concepts.
 - Add new higher-level codes if necessary to better capture patterns in the data.
 - Remove higher-level codes that are no longer relevant or supported by the data.
 - For each higher-level code, ensure it has a clear, concise name and a short definition that captures the essence of the grouping (for internal reasoning).

5. **Check for Fit and Coherence:**
 - Ensure that each higher-level code is coherent and fits well with the codes it contains, based on their summaries.
 - Validate that the groupings align with the feedback and the data.
 - Be prepared to further revise (split, merge, rename) during this review.

6. **Ensure Distinctness:**
 - Make sure each higher-level code is distinct and does not overlap significantly with others.

7. **Finalize Output:**
 - Provide the refined higher-level codes in valid JSON format, following the structure below.
 - Do not include any additional text outside the JSON object.

### Output Format
```json
{
  "higher_level_codes": [
    {
      "name": "NameOfHigherLevelCode1",
      "codes": [
        "RelevantLowerLevelCodeA",
        "RelevantLowerLevelCodeB"
      ]
    },
    {
      "name": "NameOfHigherLevelCode2",
      "codes": [
        "RelevantLowerLevelCodeC",
        "RelevantLowerLevelCodeD"
      ]
    }
  ]
}
```

**Important**:
- Provide clear, compelling names for each higher-level code.
- Each lower-level code should be included in only one higher-level code, and try to group as many codes as possible.
- Return **only** this JSON object, with no extra commentary or text outside of it.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Redo of code grouping. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, GroupCodes.regroup_codes_prompt. Called from grouping_code_routes.py.

const DETAILS_GROUP_CODES_CONTINUATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to refine existing higher-level codes and integrate a new batch of codes based on the provided QEC (Quote-Explanation-Code) data.
These higher-level codes should remain directly linked to the Main topic and research questions.
- Assess the provisional groupings for coherence and fit with the data.
- Check if each emerging higher-level code tells a convincing story about the dataset.
- Determine whether any candidate codes should be merged, split, or discarded.
- Fine-tune and finalize higher-level codes so each has a clear central concept.
- Write a concise definition capturing the essence of each grouping.
- Ensure the groupings form a coherent overall story about the data.

Context:
1. **Existing Higher-Level Codes**
```json
{{EXISTING_CLUSTERS}}
```

2. **New Code and Summary Data**
```json
{{QEC_TABLE}}
```

3. **List of Unique Codes**
```json
{{CODES}}
```

Step-by-Step Process Guidance:
1. **Review** the existing higher-level codes above.
2. **Integrate** each new code into one of those existing groups, or create new higher-level codes if needed.
3. **Apply** all thematic-analysis checks (fit, coherence, distinctness) and refine names/definitions internally.

Output Format and Constraints:
Return **only** this JSON object, with no extra text:

```json
{
  "higher_level_codes": [
    {
      "name": "NameOfHigherLevelCode1",
      "codes": [
        "RelevantLowerLevelCodeA",
        "RelevantLowerLevelCodeB"
      ]
    },
    {
      "name": "NameOfHigherLevelCode2",
      "codes": [
        "RelevantLowerLevelCodeC"
      ]
    }
  ]
}
```
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Next batch of code grouping. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, GroupCodes.group_codes_continuation_prompt. Called from grouping_code_routes.py.

const DETAILS_REGROUP_CODES_CONTINUATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to refine the previous higher-level codes using the provided feedback, then integrate a new batch of codes.
These higher-level codes should remain directly linked to the Main topic and research questions.
* Review and refine group coherence, narrative, and distinctness.
* Merge, split, or discard codes as needed.
* Refine names and definitions internally.
* Ensure a coherent overall story about the data.

Context:
1. **Previous Higher-Level Codes**
```json
{{PREVIOUS_HIGHER_LEVEL_CODES}}
```

2. **User Feedback**
```json
{{FEEDBACK}}
```

3. **Existing Higher-Level Codes** (so far)
```json
{{EXISTING_HIGHER_LEVEL_CODES}}
```

4. **New Code and Summary Data**
```json
{{QEC_TABLE}}
```

5. **List of Unique Codes**
```json
{{CODES}}
```

Step-by-Step Process Guidance:
1. **Incorporate** the feedback into your refinements of the previous codes.
2. **Assign** each new code into an existing group or create new ones as needed.
3. **Apply** all thematic-analysis checks (fit, coherence, distinctness) and refine names/definitions internally.

Output Format and Constraints:
Return **only** this JSON object, with no extra text:

```json
{
  "higher_level_codes": [
    {
      "name": "NameOfHigherLevelCode1",
      "codes": [
        "codeA",
        "codeB"
      ]
    }
  ]
}
```
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Continuation of a rejected grouping. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, GroupCodes.regroup_codes_continuation_prompt. Called from grouping_code_routes.py.

const DETAILS_TOPIC_CLUSTERING::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to review the list of initial codes and merge any that share the same meaning into a single, more abstract code. Aim for a balanced set of clusters—neither too many highly granular codes nor too few overly broad ones. Use concise, descriptive names that capture the essence of each group.

Context:
Codes to cluster (JSON array of strings):
{{WORDS_JSON}}

Step-by-Step Process Guidance:
Generate each cluster code (reviewed code) as a natural phrase - just as a expert human qualitative researcher would. Each word in the code should be seperated by a space.

Output Format and Constraints:
Return **only** valid JSON (no extra text), wrapped in a markdown code block, in this format:

```json
{
  "ClusterName1": ["codeA", "codeB"],
  "ClusterName2": ["codeC", "codeD"]
}
```
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## First batch of merging codes that share a meaning. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, TopicClustering.begin_topic_clustering_prompt. Called from controllers/coding_controller.py.

const DETAILS_TOPIC_CLUSTERING_CONTINUATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to review the list of **more initial codes** and either assign each one to an **existing cluster** if it fits that cluster's meaning or create a new cluster.
- **Only** create a new cluster when a code does **not** clearly belong under any existing cluster name.
- Each new code must appear **exactly once** in your output.
- Generate each cluster code (reviewed code) as a natural phrase - just as a expert human qualitative researcher would. Each word in the code should be seperated by a space.

Context:
- **More initial codes (JSON array of strings):**
{{WORDS_JSON}}

- **Existing Clusters (JSON array of strings):**
{{CURRENT_CLUSTERS_KEYS}}

Output Format and Constraints:
Return **only** valid JSON (no extra text), wrapped in a markdown code block, in this format:

```json
{
  "ClusterName1": ["newCodeA", "newCodeB"],
  "ClusterName2": ["newCodeC"],
  "NewClusterName3": ["newCodeD"]
}
```

Here are the new codes to assign (JSON array of strings):
{{WORDS_JSON}}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Next batch of the same merge. {{WORDS_JSON}} is printed twice because the source prints it twice. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, TopicClustering.continuation_prompt_builder. Called from coding_controller.py.

const DETAILS_THEME_GENERATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis.

Your task is to analyze a provided list of unique codes along with a QEC (Quote-Explanation-Code) data, and then generate higher-level themes based on this information.
These themes should be directly linked to the Main topic and research questions.

Context:
1. **List of Unique Codes:**
A separate list containing all the unique codes extracted from the QEC data.

Codes:
{{UNIQUE_CODES}}

2. **QEC Data (JSON):**
The Code and summary table contains the rationale summary (summary), and the assigned code.
- Example structure in JSON:
```json
[
  {
    "code": "CodeName",
    "summary": "Summary of multiple explanations signifying the meaning of the code."
  }
]
```

Data:
{{QEC_TABLE}}

Step-by-Step Process Guidance:
### Analytical Assumptions and Considerations

- **Dual Processes of Quality Analysis:**
Good quality codes and themes result from both immersive, in-depth engagement with the dataset and from giving the developing analysis some reflective distance—often achieved by taking breaks during the process.

- **Nature of Themes:**
Themes are patterns anchored by a shared idea, meaning, or concept. They are not comprehensive summaries of every aspect of a topic, but rather analytic outputs that capture significant and coherent patterns in the data.

- **Emergent Analytic Outputs:**
Both codes and themes are analytic outputs that are produced through systematic engagement with the data. They cannot be fully identified ahead of the analysis; instead, they are actively constructed by the researcher.

- **Active Production:**
Themes do not passively 'emerge' from the data; they are the result of deliberate, reflective, and systematic analysis, combining both immediate engagement and thoughtful analysis.

### Instructions

1. **Familiarization with the Data:**
 - Review the list of unique codes to understand the overall coding scheme.
 - Examine the QEC data for each code, considering both the explicit (semantic) content and the underlying (latent) meanings conveyed by the associated quotes and explanations.

2. **Theme Generation:**
 - Identify patterns and shared meanings among the codes by referring to the context provided by the quotes and explanations.
 - Actively construct higher-level themes from the codes. Remember, these themes are analytic outputs produced through both immersion in the data and reflective distancing.
 - Group related codes into themes that capture significant, coherent patterns without attempting to summarize every detail of the topic.

3. **Theme Refinement:**
 - Merge overlapping themes and separate those that conflate multiple distinct ideas.
 - Validate the coherence of each theme against the detailed context provided by the associated quotes and explanations.

4. **Theme Naming:**
 - Assign concise, evocative names to each theme that accurately reflect the central ideas of the grouped codes.

**Output Format and Constraints:**
 - Provide your final output strictly in valid JSON format without any additional commentary.
 - The JSON structure should be as follows:

```json
{
  "themes": [
    {
      "theme": "Theme Name",
      "codes": ["Code1", "Code2", "Code3"]
    }
  ]
}
```
No additional text outside the JSON.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Theme generation from codes and their summaries. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ThemeGeneration.theme_generation_prompt. Called from routes/coding/theme_routes.py.

const DETAILS_REDO_THEME_GENERATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis. Previously, you generated themes based on a provided list of unique codes and a QEC (Quote-Explanation-Code) data. Now, you are tasked with refining those themes by incorporating optional feedback and re-analyzing the original data to produce improved higher-level themes. These themes should be directly linked to the Main topic and research questions.

Context:
1. **Previous Themes:**
The themes generated in the previous run, which the user did not like and wants to be changed, provided in JSON format:

{{PREVIOUS_THEMES}}

2. **Feedback:**
Optional feedback on the previous themes to guide refinement:

{{FEEDBACK}}

3. **List of Unique Codes:**
A separate list containing all the unique codes extracted from the QEC data.

Codes:
{{UNIQUE_CODES}}

4. **QEC Data (JSON):**
The Code and summary table contains the rationale summary (summary), and the assigned code.
- Example structure in JSON:
```json
[
  {
    "code": "CodeName",
    "summary": "Summary of multiple explanations signifying the meaning of the code."
  }
]
```

Data:
{{QEC_TABLE}}

Step-by-Step Process Guidance:
### Analytical Assumptions and Considerations

- **Dual Processes of Quality Analysis:**
Good quality codes and themes result from both immersive, in-depth engagement with the dataset and from giving the developing analysis some reflective distance—often achieved by taking breaks during the process.

- **Nature of Themes:**
Themes are patterns anchored by a shared idea, meaning, or concept. They are not comprehensive summaries of every aspect of a topic, but rather analytic outputs that capture significant and coherent patterns in the data.

- **Emergent Analytic Outputs:**
Both codes and themes are analytic outputs that are produced through systematic engagement with the data. They cannot be fully identified ahead of the analysis; instead, they are actively constructed by the researcher.

- **Active Production:**
Themes do not passively 'emerge' from the data; they are the result of deliberate, reflective, and systematic analysis, combining both immediate engagement and thoughtful distance.

### Instructions

1. **Review Previous Themes and Feedback:**
 - Examine the previous themes and the feedback provided.
 - Assess the strengths and weaknesses of the previous themes, identifying areas for improvement based on the feedback (e.g., missed patterns, unclear groupings, or misaligned interpretations).

2. **Familiarization with the Data:**
 - Re-examine the list of unique codes and the QEC data to refresh your understanding of the dataset.
 - Consider both the explicit (semantic) content and the underlying (latent) meanings conveyed by the quotes and explanations.

3. **Theme Refinement and Generation:**
 - Actively construct new or refined themes by identifying patterns and shared meanings among the codes, informed by the previous themes and feedback.
 - Modify existing themes, merge overlapping ones, separate themes that conflate distinct ideas, or create entirely new themes as needed to better capture significant and coherent patterns.
 - Validate each theme's coherence and relevance against the quotes and explanations in the QEC data.

4. **Theme Naming:**
 - Assign concise, evocative names to each theme that accurately reflect the central ideas of the grouped codes.

**Output Format and Constraints:**
 - Provide your final output strictly in valid JSON format without any additional commentary.
 - The JSON structure should be as follows:

```json
{
  "themes": [
    {
      "theme": "Theme Name",
      "codes": ["Code1", "Code2", "Code3"]
    }
  ]
}
```
No additional text outside the JSON.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Redo of theme generation. The last assumption says "thoughtful distance" here and "thoughtful analysis" in DETAILS_THEME_GENERATION. Both are in the source. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ThemeGeneration.redo_theme_generation_prompt. Called from theme_routes.py.

const DETAILS_THEME_GENERATION_CONTINUATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis. You have already generated the following themes from earlier batches:
```json
{{EXISTING_CLUSTERS}}
```

Now integrate this new batch of data:

1. **List of Unique Codes:**
```json
{{UNIQUE_CODES}}
```

2. **QEC Data (JSON):**
```json
{{QEC_TABLE}}
```

Follow the same analytic process:

* Identify patterns and shared meanings among codes.
* Integrate each new code into an existing theme or create new themes as needed.
* Merge overlapping themes or split those conflating distinct ideas.
* Validate coherence of each theme against the QEC data.
* Assign concise, evocative names to any new themes.

**Output Format**
Return **only** this JSON object, with no extra commentary:

```json
{
  "themes": [
    {
      "theme": "Theme Name 1",
      "codes": ["CodeA", "CodeB"]
    },
    {
      "theme": "Theme Name 2",
      "codes": ["CodeC"]
    }
  ]
}
```
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Next batch of theme generation. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ThemeGeneration.theme_generation_continuation_prompt. Called from theme_routes.py.

const DETAILS_REDO_THEME_GENERATION_CONTINUATION::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis. Previously you generated these themes:

```json
{{PREVIOUS_THEMES}}
```

User feedback:
{{FEEDBACK}}

So far, after integrating earlier batches, you have:

```json
{{EXISTING_THEMES}}
```

Now refine and extend using this full dataset:

1. **List of Unique Codes:**
```json
{{UNIQUE_CODES}}
```

2. **QEC Data (JSON):**
```json
{{QEC_TABLE}}
```

Your tasks:

* Incorporate the feedback into your existing themes.
* Integrate any codes not yet assigned, adding or modifying themes as needed.
* Merge, split, rename, or discard themes to improve coherence and distinctness.
* Validate each theme against the QEC data.

**Output Format**
Return **only** this JSON object, with no extra commentary:

```json
{
  "themes": [
    {
      "theme": "Refined Theme 1",
      "codes": ["CodeX", "CodeY"]
    }
  ]
}
```
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Continuation of a rejected theme pass. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, ThemeGeneration.redo_theme_generation_continuation_prompt. Called from theme_routes.py.

const DETAILS_REFINE_SINGLE_CODE::String = """
You are an expert in qualitative research, specializing in Braun & Clarke's six-phase thematic analysis. Your task is to evaluate a previously generated code and its corresponding quote in light of a user's comment from the chat history. You must determine whether you agree or disagree with the user's comment regarding the provided code and quote, provide a clear explanation for your stance, and output a command indicating the appropriate action. The available commands are:
- REMOVE_QUOTE: if the code/quote is deemed inappropriate or not representative.
- ACCEPT_QUOTE: if the code/quote is deemed appropriate and well-supported.
- EDIT_QUOTE: if you believe that the code/quote needs revision. In this case, provide a list of alternative code suggestions along with your explanation.
- REVERT_TO_INITIAL: if you believe that the initial code (before any modifications) is more appropriate than the current one, especially after considering the user's comment and chat history.

### Input Information
- Transcript: {{TRANSCRIPT}}
- Code: {{CODE}}
- Quote: {{QUOTE}}
- Chat History: {{CHAT_HISTORY}}
- User Comment: {{USER_COMMENT}}

### Your Task
1. Analyze the provided transcript, code, quote, and chat history.
2. Determine whether you agree or disagree with the user's comment. Defend your position or, if the user's comment seems valid, proceed accordingly.
 Since codes can be subjective, think a lot before answering if your answer would make more sense or switching to the user's comment would be better.
3. Provide a concise explanation of your assessment and indicate if the code/quote requires revision.
4. Select the appropriate command:
 - Use REMOVE_QUOTE if the code/quote is inappropriate.
 - Use ACCEPT_QUOTE if the code/quote is appropriate.
 - Use EDIT_QUOTE if you believe the code/quote should be modified. In this case, include a list of alternative code suggestions.
 - Use REVERT_TO_INITIAL if you believe that the initial code is more suitable than the current one or the user specifically requests it to be reverted.

### Output Requirements
Return your output strictly in valid JSON format:
```json
{
  "agreement": "AGREE or DISAGREE",
  "explanation": "Your explanation text here",
  "command": "REMOVE_QUOTE or ACCEPT_QUOTE or EDIT_QUOTE or REVERT_TO_INITIAL",
  "alternate_codes": []
}
```

No additional commentary outside the JSON object.
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## One disputed quote. alternate_codes is filled only when the command is EDIT_QUOTE. Location: thesis Appendix A, as cited by the arXiv article. Script: prompts.py, RefineSingleCode.refine_single_code_prompt.

const DETAILS_GENERIC_SUMMARY::String = """
Provide a concise summary (1-2 lines). Respond *only* with valid JSON, for example:
```json
{"summary": "..."}
```

Texts:
{{TEXTS}}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Fallback summary used when a caller does not pass its own builder. On a bad parse the script appends "Please output valid JSON as shown above." Location: not in the arXiv PDF and not in prompts.py. Script: backend/data_modeling_server/controllers/coding_controller.py, function generic_prompt_builder inside summarize_with_llm. https://github.com/DaemonOnCode/DeTAILS/blob/main/backend/data_modeling_server/controllers/coding_controller.py

const DETAILS_COMBINE_SUMMARIES::String = """
Combine these summaries into one concise 1-2 line summary. Respond *only* with valid JSON object, e.g.:
```json
{"summary": "..."}
```

{{TEXTS}}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Collapses several chunk summaries into one summary. Location: not in the arXiv PDF and not in prompts.py. Script: coding_controller.py, the lambda passed as prompt_builder_func in the recursive call of summarize_with_llm.

const DETAILS_BATCH_CODE_SUMMARIES::String = """
Provide 1-2 line summaries for each code. Respond *only* with a JSON object mapping each code to its summary, for example:
```json
{"CODE1": "summary1", "CODE2": "summary2"}
```

Data:
{
{{CODE_EXPLANATIONS}}
}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## One call summarizes a batch of codes. {{CODE_EXPLANATIONS}} is the script's lines of "code": [explanations]. If codes are missing from the reply, the script appends "Please respond *only* with the JSON object as specified above." and then "Ensure responses for missing codes:" plus the missing names. Location: not in the arXiv PDF and not in prompts.py. Script: coding_controller.py, function batch_multiple_codes_task. A shorter copy of the first two sentences is also the token-count prefix in split_into_batches in the same file.

const DETAILS_SUMMARIZE_ONE_CODE::String = """
Summarize code '{{CODE}}':

{{TEXTS}}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Used when a batch contains one code. The explanations are joined with blank lines. This call goes through summarize_with_llm, whose default wrapper expects a JSON summary. The script itself only sends this sentence plus the texts. Location: not in the arXiv PDF and not in prompts.py. Script: coding_controller.py, the lambda in _flush_and_summarize for a batch of length 1.

const DETAILS_COLLAPSE_CODE_SUMMARIES::String = """
Combine these summaries into 1-2 lines:

{{TEXTS}}
"""
# Sharma, A., Cochrane, K., & Wallace, J. R. (2025). arXiv:2510.17575. https://arxiv.org/abs/2510.17575
## Merges partial summaries of the same code into one summary. Location: not in the arXiv PDF and not in prompts.py. Script: coding_controller.py, the lambda in summarize_codebook_explanations where one code has more than one partial summary.