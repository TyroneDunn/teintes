module Teintes.Core.Colours.Domain.Store where

import Teintes.Core.App.Domain ( ID, Result )
import Teintes.Core.Colours.Domain.Colour ( Colour )
import Teintes.Core.Colours.Domain.Map ( ColoursMap )

data ColoursStore
  = ColoursStore { csGetColours   :: GetColours
                 , csGetColour    :: GetColour
                 , csAddColour    :: AddColour
                 , csModifyColour :: ModifyColour
                 , csRemoveColour :: RemoveColour
                 , csColourExists :: ColourExists }

type GetColours   = IO (Result ColoursMap)
type GetColour    = ID -> IO (Result (ID, Colour))
type AddColour    = ID -> Colour -> IO (Result ())
type ModifyColour = ID -> Colour -> IO (Result ())
type RemoveColour = ID -> IO (Result ())
type ColourExists = ID -> IO (Result Bool)
