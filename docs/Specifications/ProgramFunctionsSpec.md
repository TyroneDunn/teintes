
### Program Functions
  interactive tui
  init -- Initialises a new project
  crudColour
  crudMixture
  crudPigment
  report --filetype (csv, md, ...) --target FILEPATH   --filter  --sort  --page...
    this command can replace read commands


### Cli Spec *** - Develop further...
  Standard Command Line Interface
  

#### (1) default
output: given no input, display help

usage: teintes [<options>]
    -h, --help            show help
    -v, --version         show version


#### (2) Init
input:  name, desc, author, version (optional)
output: constructed teintes repository, result msg
notes:  should probably be interactive by default,
          use cabal init or npm init or ng init as ref

usage: teintes init [<options>]
    -v, --verbose         be verbose
    -i, --interactive     interactive picking


#### (3) Show
output: Presents data. Default output is stdout.

usage: teintes report [<options>] <name> <code> <colourman> <series>
    -f FILTER ID          filter data, optional ID arg
    -s SORTBY ORDER
    -p INDEX LIMIT
    
    --cid ID              filter colour
    --mid ID              filter mixture
    --pid ID              filter pigment   

    -v, --verbose         be verbose
    -i, --interactive     interactive picking

    -f, --format FORMAT   output data format, fmt :: csv | json | ..., can add more later
    -d, --destination PATH
                          target destination


// TODO - Determine if this interface can be implemented
#### (4.1) Add
output: add record to store. return result msg.
notes: interactive mode will help with supplying args without cluttering command
       consider using subcommand def
       resource :: Pigment, Mixture, Colour

usage: teintes add <resource> <params>... [<options>]
    -v, --verbose         be verbose
    -i, --interactive     interactive picking


#### (4.2) Edit
output: edit record in store. return result msg.
notes: interactive mode will help with supplying args without cluttering command
       consider using subcommand def
       resource :: Pigment, Mixture, Colour

usage: teintes edit <resource> <id> [<options>]
    -v, --[no-]verbose    be verbose
    -i, --interactive     interactive picking


...


// #### (4.1) Add Pigment
// output: add pigment record to permanent store, result msg
// notes:  although interactive mode not necessary, it is nice bc some non-interactive app commands will have many arguments\
// 
// usage: teintes addpigment [<options>] <name> <code> <colourman> <series>
//     -v, --verbose         be verbose
//     -i, --interactive     interactive picking


### (5.1) Add Demi-Teinte
// TODO - Rename Mixture to DemiTeinte
...


### (6.1) Add Teinte
...



---

-- References:
usage: git add [<options>] [--] <pathspec>...

    -n, --[no-]dry-run    dry run
    -v, --[no-]verbose    be verbose

    -i, --[no-]interactive
                          interactive picking
    -p, --[no-]patch      select hunks interactively
    -e, --[no-]edit       edit current diff and apply
    -f, --[no-]force      allow adding otherwise ignored files
    -u, --[no-]update     update tracked files
    --[no-]renormalize    renormalize EOL of tracked files (implies -u)
    -N, --[no-]intent-to-add
                          record only the fact that the path will be added later
    -A, --[no-]all        add changes from all tracked and untracked files
    --[no-]ignore-removal ignore paths removed in the working tree (same as --no-all)
    --[no-]refresh        don't add, only refresh the index
    --[no-]ignore-errors  just skip files which cannot be added because of errors
    --[no-]ignore-missing check if - even missing - files are ignored in dry run
    --[no-]sparse         allow updating entries outside of the sparse-checkout cone
    --[no-]chmod (+|-)x   override the executable bit of the listed files
    --[no-]pathspec-from-file <file>
                          read pathspec from file
    --[no-]pathspec-file-nul
                          with --pathspec-from-file, pathspec elements are separated with NUL character

