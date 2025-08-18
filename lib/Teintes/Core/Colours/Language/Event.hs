{-# LANGUAGE GADTs #-}
module Teintes.Core.Colours.Language.Event where

import Teintes.Core.App.Domain ( ID, Error )
import Teintes.Core.Colours.Domain ( Colour, ColoursMap )
import Control.Monad.Free ( Free(..) )

type ColoursStoreL = Free ColoursStoreF

data ColoursStoreF next
  = forall a. ParseColoursStoreApi (ColoursStoreApiL a) (a -> next)

instance Functor ColoursStoreF where
  fmap g (ParseColoursStoreApi script next) = ParseColoursStoreApi script (g . next)

parseColoursStoreApi :: ColoursStoreApiL a -> ColoursStoreL a
parseColoursStoreApi script = Free (ParseColoursStoreApi script Pure)

type ColoursStoreApiL = Free ColoursStoreApiF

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
