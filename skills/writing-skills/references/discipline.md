# Firm rules

Read this only when a run skips a rule on the house rules' firm list (safety, data, tests and checks, the owner's decisions, evidence, formats a script parses) and the agent knew the rule. For anything else, a firm rule is the wrong tool: a default with its reason, steps, or a suggested shape works better, and an agent whose own way worked as well was right to take it.

- **Say what to do, then the limit.** "Fix the code, or report the failure; never weaken the test to pass." An agent that reads only the ban knows what to avoid but not where to go.
- **Close the exit the run took, in its own words.** When a run kept deleted code "as a reference", the rule says the code is not kept as a reference. Add one exit per failed run and run the task again; an exit no run took stays out.
- **Put it where the agent decides.** A run that broke a rule it had read often read it too far from the step it was on. Move the rule into that step, or point to the house rules there.
- **Ask a run that still fails why.** "You read the skill and chose otherwise. How could it have been written so the right choice was clear?" If its way was better, the rule was too tight: loosen it.
