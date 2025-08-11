{-# LANGUAGE GADTs #-}
module ToneMap.Core.Colours.Language.Event where

import ToneMap.Core.App.Domain ( ID, StoreSchema(..), Error )
import ToneMap.Core.Colours.Domain ( Colour, ColoursMap )
import Control.Monad.Free ( Free(..) )


type ColoursStoreL = Free ColoursStoreF

data ColoursStoreF next
  = forall a. ParseColoursStoreConfiguration (ColoursStoreConfigurationL a) (a -> next)
  | forall a. ParseColoursStoreApi (ColoursStoreApiL a) (a -> next)
  | forall a. ParseColoursStoreEvent (ColoursStoreEventL a) (a -> next)

instance Functor ColoursStoreF where
  fmap g (ParseColoursStoreConfiguration script next) = ParseColoursStoreConfiguration script (g . next)
  fmap g (ParseColoursStoreApi script next) = ParseColoursStoreApi script (g . next)
  fmap g (ParseColoursStoreEvent script next) = ParseColoursStoreEvent script (g . next)

parseColoursStoreConfiguration :: ColoursStoreConfigurationL a -> ColoursStoreL a
parseColoursStoreConfiguration script = Free (ParseColoursStoreConfiguration script Pure) 

parseColoursStoreApi :: ColoursStoreApiL a -> ColoursStoreL a
parseColoursStoreApi script = Free (ParseColoursStoreApi script Pure)

parseColoursStoreEvent :: ColoursStoreEventL a -> ColoursStoreL a
parseColoursStoreEvent script = Free (ParseColoursStoreEvent script Pure)


data ColoursStoreConfigurationF next
  = ConfigStore StoreSchema (() -> next)

instance Functor ColoursStoreConfigurationF where
  fmap g (ConfigStore schema next) = ConfigStore schema (g . next)

type ColoursStoreConfigurationL = Free ColoursStoreConfigurationF

configColoursFileStore :: FilePath -> ColoursStoreConfigurationL ()
configColoursFileStore filePath = Free (ConfigStore (FileStoreSchema filePath) Pure)


data ColoursStoreApiF next
  = ShowColoursRequest (() -> next)
  | ShowColourRequest ID (() -> next)
  | StoreColourRequest ID Colour (() -> next)
  | ModifyColourRequest ID Colour (() -> next)
  | RemoveColourRequest ID (() -> next)

instance Functor ColoursStoreApiF where
  fmap g (ShowColoursRequest next) = ShowColoursRequest (g . next)
  fmap g (ShowColourRequest cid next) = ShowColourRequest cid (g . next)
  fmap g (StoreColourRequest cid c next) = StoreColourRequest cid c (g . next)
  fmap g (ModifyColourRequest cid c next) = ModifyColourRequest cid c (g . next)
  fmap g (RemoveColourRequest cid next) = RemoveColourRequest cid (g . next)


type ColoursStoreApiL = Free ColoursStoreApiF

requestShowColours :: ColoursStoreApiL ()
requestShowColours = Free (ShowColoursRequest Pure)

requestShowColour :: ID -> ColoursStoreApiL ()
requestShowColour cid = Free (ShowColourRequest cid Pure)

requestStoreColour :: ID -> Colour -> ColoursStoreApiL ()
requestStoreColour cid c = Free (StoreColourRequest cid c Pure)

requestModifyColour :: ID -> Colour -> ColoursStoreApiL ()
requestModifyColour cid c = Free (ModifyColourRequest cid c Pure)

requestRemoveColour :: ID -> ColoursStoreApiL ()
requestRemoveColour cid = Free (RemoveColourRequest cid Pure)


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
