# Language Spec Esquisse


### Grammar Draft

Program        -> Stmts
Stmts          -> Stmt NewLine Stmts | Stmt
Stmt           -> Cmd | Decl

Cmd            -> Remove
                | View
                | InsertCmp
                | RemoveCmp

View           -> view (Id | all (prints a report of the project) | pure tones | impure tones)
Remove         -> rm Id
InsertCmp      -> Proportion Id +> Id  -- TODO - revise operators, these are used in Haskell...
-- InsertCmps     -> Proportion Id +> Proportion Id +> ... +> Id
RemoveCmp      -> Id <* Id             --        <* applicative op
? EditPigment  -- TODO - define cmd

Decl          -> ImpureColour | PureColour
PureColour    -> Name Code Mftr Ser
ImpureColour  -> Id = Proportion Id Component  -- replace w/ Components
-- Components -> ...
Component     -> : Proportion Id Component | ɛ

Id            -> Letter Alphanum+ \ Keywords
Proportion    -> Integer
Keywords      -> { all, rm, view ... }

NewLine       -> ...
Integer       -> ...
Letter        -> ...
Alphanum      -> ...
WhiteSpace    -> ...



### Feature Brainstorm

TODO - Research Constraint Programming

Constraint Feature
What:
  Describe Tone Relations
        x is darker than y
        x is less chromatic than y
        x is more blue than y
        y is red
        z is same value as w
        v is less red than w and z
        ...
Why?
  To produce a data representation of logically sound HCL values of a picture
        x = H red, C 1, L 1
        x = H > red, C 2, L 2

With more constraints, more accurate approximations and representations can
be made...
With two variables, the output will be a notan sketch, with more constraints
more nuance can be gained...
There is no algorithm to verify the veracity of constraints but we can generate
sound arguments that satisfy constraints

Output:
All variables mentioned
Addresses all components mentioned
  Unknown relations can provide insight for priority target constraints
All relation values are normalised and reduced to GCD
  Values compared with Values, Chromas compared with Chromas, to
  define property Normal, eg Chroma Normal (0..1), X: Chroma 0.88

Keying normal relation values is responsibility of user, although
variables referencing actual tones helps

There are three kind of outputs,
  Normal Value approximations: 0.88
  Non-Concrete Relations: Purple-Blue, Light: <1
    eg x < z, y < z, z = 1 => x & y <1, because we can't yet say x == y and give them the same value approximation...
       if x == y, we can say x & y = 0, z = 1

Possible relation targets
chroma, light, hue, edge sharpness...


Constraints have data dependencies:
tone relations require concrete HCL values...


The truth of a picture is self-evident when seen, but at the same time, it is
difficult to say what is wrong with a bad picture other than it is clearly wrong.
This approach aims to solve that problem by composing all constraints together
such that all invariants are upheld and a surely correct picture is formed.
This supposes that the set of deviations from a target are always discrete and
determinable, and by eliminating all deviations, one arrives at the target,
like removing contaminants from a solution in order to arrive at a pure metal,
**or at the very least, a purer metal**...


When contradictory constrains are supplied they should be presented to the user
and ought to be resolved immediatly
  e.g. x is darker than y and y is darker than x yields error and choice must be
       made between either of the two statements

We can start with relations between the pure tones
Perhaps we can define constraints that apply to impure tones
  e.g. the mixture of a tone with its complement results in a tone with
       less chroma
       This results in the following behavior:
       constraint: x = CadRed + green
       result      CadRed: Chroma 1, x: Chroma <1

Start with obvious relations, there are less likely to produce contradictions.
Progress onto more nuance relationships when a sound base is established.
Finding the final tone relations with require the most discernment and care.
This is why it is hard to finish a picture without ruining the Harmony of the whole.

