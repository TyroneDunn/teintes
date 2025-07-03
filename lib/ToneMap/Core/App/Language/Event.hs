module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, Model )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
import ToneMap.Core.Colours.Event ( ColoursEvent )
import ToneMap.Core.Mixtures.Event ( MixturesEvent )
import ToneMap.Core.Pigments.Language.Event ( PigmentsEvent )

{- Note
I may have to convert this ADT eDSL into a Free eDSL in order
to define an initialise app script. This script describes
defining the input and output workers.
This had significant consequences: the parsers will have to be
redefined; all event scripts will have to be redefined.
The main difference between event and effect handling is that
event handling will be pure, synchronous, and deterministic.

I have some naive questions at the moment:
How will the accumulation of effects occur when parse the Free
event eDSL?
Can I produce individual effects and concatente them into a
single effect script? - This would be useful
TODO - test if the join function can provide this functionality

Its simple really :'D
Concatenation of scripts is done using the monadic machinery. Duh.
It main consideration now is how do we accumulate effects
given l1 :: Event Effect
      l2 :: Event Effect
how do we define a script such that
 l1 >> l2 yields (l1's Effect) + (l2's Effect)


reverse of pure machinery:
define script that accepts previous effects, in the first case
it will be a null effect.
Then parse the current scripts effects and prepend the argument
effects to the current using effect's monad machinery (>>)

On the parser side, every parse fucntion will require a effect
script to prepend... something like:
parse :: Effect -> Event -> Effect

surely theres a way to do it with the next pattern...

Requirements:
Event Scripts, from the user's pov, should not know about effects.
Perhaps then, the parse 'runtime' bts handles effect accumulation
somehow.

---

Event can be made to describe a computation, not simply an event.
The computation it describes returns an Effect result.

Event Effect -- event script returns Effect after parsing
-}


-- TODO *** - Convert event eDSL to Free Monad eDSL
--            Create a new git branch before you do this
-- TODO - Append: OutputEvent, InputEvent
data Event
  = AEv AppEvent
  | PEv PigmentsEvent
  | MEv MixturesEvent
  | CEv ColoursEvent
-- | OEv OutputEvent
-- | IEv InputEvent

data AppEvent
  = KeyPressed Char                 -- TODO - Move to Input.Language.Event
  | PutError Error
  | RequestRender RenderRequestData -- TODO - Move to Output.Language.Event
                                    --   Or not, as render is dealt with by updating
                                    --   the model, ie. an app responsibility...

keyPressed :: Char -> Event
keyPressed = AEv . KeyPressed

putError :: Error -> Event
putError = AEv . PutError

requestRender :: RenderRequestData -> Event
requestRender = AEv . RequestRender

requestRenderModel :: Maybe Model -> Model -> Event
requestRenderModel oldMdl currentMdl =
  requestRender (RenderModel oldMdl currentMdl)
