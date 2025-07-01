module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error )
import ToneMap.Core.App.Domain.Render ( RenderRequestData )
import ToneMap.Core.Colours.Event ( ColoursEvent )
import ToneMap.Core.Mixtures.Event ( MixturesEvent )
import ToneMap.Core.Pigments.Language.Event ( PigmentsEvent )

data Event
  = AEv AppEvent
  | PEv PigmentsEvent
  | MEv MixturesEvent
  | CEv ColoursEvent

data AppEvent
  = KeyPressed Char
  | PutError Error
  | RequestRender RenderRequestData

keyPressed :: Char -> Event
keyPressed = AEv . KeyPressed

putError :: Error -> Event
putError = AEv . PutError

requestRender :: RenderRequestData -> Event
requestRender = AEv . RequestRender
