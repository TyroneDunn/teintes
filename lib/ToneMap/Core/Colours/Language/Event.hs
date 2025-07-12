module ToneMap.Core.Colours.Language.Event where

import ToneMap.Core.App.Domain ( ID, StoreSchema(..), Error )
import ToneMap.Core.Colours.Domain ( Colour, ColoursMap )
import Control.Monad.Free ( Free(..) )

data ColoursStoreDeclarationF next
  = DeclareStore StoreSchema (() -> next)

instance Functor ColoursStoreDeclarationF where
  fmap g (DeclareStore schema next) = DeclareStore schema (g . next)

type ColoursStoreDeclarationL = Free ColoursStoreDeclarationF

declareColoursFileStore :: FilePath -> ColoursStoreDeclarationL ()
declareColoursFileStore filePath = Free (DeclareStore (FileStoreSchema filePath) Pure)


data ColoursStoreApiF next
  = LoadColoursRequest (() -> next)
  | LoadColourRequest ID (() -> next)
  | StoreColourRequest ID Colour (() -> next)

instance Functor ColoursStoreApiF where
  fmap g (LoadColoursRequest next) = LoadColoursRequest (g . next)
  fmap g (LoadColourRequest cid next) = LoadColourRequest cid (g . next)
  fmap g (StoreColourRequest cid c next) = StoreColourRequest cid c (g . next)

type ColoursStoreApiL = Free ColoursStoreApiF

requestLoadColours :: ColoursStoreApiL ()
requestLoadColours = Free (LoadColoursRequest Pure)

requestLoadColour :: ID -> ColoursStoreApiL ()
requestLoadColour cid = Free (LoadColourRequest cid Pure)

requestStoreColour :: ID -> Colour -> ColoursStoreApiL ()
requestStoreColour cid c = Free (StoreColourRequest cid c Pure)


data ColoursStoreEventF next
  = ColourLoaded ID Colour (() -> next)
  | LoadColourFailed ID Error (() -> next)
  | ColoursLoaded ColoursMap (() -> next)
  | LoadColoursFailed Error (() -> next)
  | ColourStored ID Colour (() -> next)
  | StoreColourFailed ID Colour Error (() -> next)
  
instance Functor ColoursStoreEventF where
  fmap g (ColourLoaded cid c next) = ColourLoaded cid c (g . next)
  fmap g (LoadColourFailed cid err next) = LoadColourFailed cid err (g . next)
  fmap g (ColoursLoaded cs next) = ColoursLoaded cs (g . next)
  fmap g (LoadColoursFailed err next) = LoadColoursFailed err (g . next)
  fmap g (ColourStored cid c next) = ColourStored cid c (g . next)
  fmap g (StoreColourFailed cid c err next) = StoreColourFailed cid c err (g . next)

type ColoursStoreEventL = Free ColoursStoreEventF

colourLoaded :: ID -> Colour -> ColoursStoreEventL ()
colourLoaded cid c = Free (ColourLoaded cid c Pure)

loadColourFailed :: ID -> Error -> ColoursStoreEventL ()
loadColourFailed cid err = Free (LoadColourFailed cid err Pure)

coloursLoaded :: ColoursMap -> ColoursStoreEventL ()
coloursLoaded cs = Free (ColoursLoaded cs Pure)

loadColoursFailed :: Error -> ColoursStoreEventL ()
loadColoursFailed err = Free (LoadColoursFailed err Pure)

colourStored :: ID -> Colour -> ColoursStoreEventL ()
colourStored cid c = Free (ColourStored cid c Pure) 

storeColourFailed :: ID -> Colour -> Error -> ColoursStoreEventL ()
storeColourFailed cid c err = Free (StoreColourFailed cid c err Pure)
