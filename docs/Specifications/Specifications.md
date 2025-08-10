-- Happy w this level of detail, just focus on UI spec...


### Summary
A colour data management CLI tool. A tool for advanced painter's to document and aid in the composition of complex colour schemas.


### Research and Motivation
Current processes are direct, rapid and destructive. This proves successful in idea exploration but falls short in refinement processes.
Not having a formal definition of a colour schema leads to more errors due to having to deduce an equation for every select tone. In addition, corrections gradually decrease overall quality of the direct effect.
Additional motivations include simply learning how to build systems and tools in Haskell.


### Program Functions
  init -- Initialises a new project
  add RESOURCE
  show  --filetype (csv, md, ...) --target FILEPATH   --filter  --sort  --page...
  rm RESOURCE
  update RESOURCE
  


### User Interface *** - Develop further...
  Standard Command Line Interface
  -- todo - use git or another cli as reference, describe docs


### Permanent Storage
  Use very simple and common data representation -> csv.
  Why? It is simple. Language & Platform agnostic. Future-Proof. Non-Proprietery.
