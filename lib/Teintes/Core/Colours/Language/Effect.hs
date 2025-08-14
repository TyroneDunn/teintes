module Teintes.Core.Colours.Language.Effect where

import Teintes.Core.App.Domain ( ID, Result, StoreSchema, Error )
import Teintes.Core.Colours.Domain ( Colour, ColoursMap )
import Control.Monad.Free ( Free(..) )
import Data.Either.Validation

type ColoursStoreControlL = Free ColoursStoreControlF

data ColoursStoreControlF next
  = LoadColours (Result ColoursMap -> next)
  | LoadColour ID (Result Colour -> next)
  | StoreColour ID Colour (Result () -> next)
  | ModifyColour ID Colour (Result () -> next)
  | RemoveColour ID (Result () -> next)
  | ShowColour ID Colour (() -> next)
  | ShowColours ColoursMap (() -> next)
  | ColoursDependOnMixture ID (Validation [Error] Bool -> next)
  | ColoursDependOnPigment ID (Validation [Error] Bool -> next)

instance Functor ColoursStoreControlF where
  fmap g (LoadColours next) = LoadColours (g . next)
  fmap g (LoadColour cid next) = LoadColour cid (g . next)
  fmap g (StoreColour cid c next) = StoreColour cid c (g . next)
  fmap g (ModifyColour cid c next) = ModifyColour cid c (g . next)
  fmap g (RemoveColour cid next) = RemoveColour cid (g . next)
  fmap g (ShowColour cid c next) = ShowColour cid c (g . next)
  fmap g (ShowColours cs next) = ShowColours cs (g . next)
  fmap g (ColoursDependOnMixture mid next) = ColoursDependOnMixture mid (g . next)
  fmap g (ColoursDependOnPigment pid next) = ColoursDependOnPigment pid (g . next)

loadColours :: ColoursStoreControlL (Result ColoursMap)
loadColours = Free (LoadColours Pure)

loadColour :: ID -> ColoursStoreControlL (Result Colour)
loadColour cid = Free (LoadColour cid Pure)

storeColour :: ID -> Colour -> ColoursStoreControlL (Result ())
storeColour cid c = Free (StoreColour cid c Pure)

modifyColour :: ID -> Colour -> ColoursStoreControlL (Result ())
modifyColour cid c = Free (ModifyColour cid c Pure)

removeColour :: ID -> ColoursStoreControlL (Result ())
removeColour cid = Free (RemoveColour cid Pure)

showColour :: ID -> Colour -> ColoursStoreControlL ()
showColour cid c = Free (ShowColour cid c Pure)

showColours :: ColoursMap -> ColoursStoreControlL ()
showColours cs = Free (ShowColours cs Pure)

coloursDependOnMixture :: ID -> ColoursStoreControlL (Validation [Error] Bool)
coloursDependOnMixture mid = Free (ColoursDependOnMixture mid Pure)

coloursDependOnPigment :: ID -> ColoursStoreControlL (Validation [Error] Bool)
coloursDependOnPigment pid = Free (ColoursDependOnPigment pid Pure)
