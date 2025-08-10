{-# LANGUAGE GADTs #-}
module ToneMap.Core.Pigments.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID, StoreSchema(..) )
import ToneMap.Core.Pigments.Domain ( Pigment, PigmentsMap )
import Control.Monad.Free ( Free(..) )

type PigmentsStoreL = Free PigmentsStoreF

data PigmentsStoreF next
  = forall a. ParsePigmentsStoreConfiguration (PigmentsStoreConfigurationL a) (a -> next)
  | forall a. ParsePigmentsStoreApi (PigmentsStoreApiL a) (a -> next)
  | forall a. ParsePigmentsStoreEvent (PigmentsStoreEventL a) (a -> next)

instance Functor PigmentsStoreF where
  fmap g (ParsePigmentsStoreConfiguration script next) = ParsePigmentsStoreConfiguration script (g . next)
  fmap g (ParsePigmentsStoreApi script next) = ParsePigmentsStoreApi script (g . next)
  fmap g (ParsePigmentsStoreEvent script next) = ParsePigmentsStoreEvent script (g . next)

parsePigmentsStoreConfiguration :: PigmentsStoreConfigurationL a -> PigmentsStoreL a
parsePigmentsStoreConfiguration script = Free (ParsePigmentsStoreConfiguration script Pure) 

parsePigmentsStoreApi :: PigmentsStoreApiL a -> PigmentsStoreL a
parsePigmentsStoreApi script = Free (ParsePigmentsStoreApi script Pure)

parsePigmentsStoreEvent :: PigmentsStoreEventL a -> PigmentsStoreL a
parsePigmentsStoreEvent script = Free (ParsePigmentsStoreEvent script Pure)


type PigmentsStoreConfigurationL = Free PigmentsStoreConfigurationF

data PigmentsStoreConfigurationF next
  = ConfigStore StoreSchema (() -> next)

instance Functor PigmentsStoreConfigurationF where
  fmap g (ConfigStore schema next) = ConfigStore schema (g . next)

configPigmentsFileStore :: FilePath -> PigmentsStoreConfigurationL ()
configPigmentsFileStore filePath = Free (ConfigStore (FileStoreSchema filePath) Pure)


type PigmentsStoreApiL = Free PigmentsStoreApiF

data PigmentsStoreApiF next
  = LoadPigmentsRequest (() -> next)
  | LoadPigmentRequest ID (() -> next)
  | StorePigmentRequest ID Pigment (() -> next)
  | UpdatePigmentRequest ID Pigment (() -> next)
  | RemovePigmentRequest ID (() -> next)

instance Functor PigmentsStoreApiF where
  fmap g (LoadPigmentsRequest next) = LoadPigmentsRequest (g . next)
  fmap g (LoadPigmentRequest pid next) = LoadPigmentRequest pid (g . next)
  fmap g (StorePigmentRequest pid p next) = StorePigmentRequest pid p (g . next)
  fmap g (UpdatePigmentRequest pid p next) = UpdatePigmentRequest pid p (g . next)
  fmap g (RemovePigmentRequest pid next) = RemovePigmentRequest pid (g . next)
  

requestLoadPigments :: PigmentsStoreApiL ()
requestLoadPigments = Free (LoadPigmentsRequest Pure)

requestLoadPigment :: ID -> PigmentsStoreApiL ()
requestLoadPigment pid = Free (LoadPigmentRequest pid Pure)

requestStorePigment :: ID -> Pigment -> PigmentsStoreApiL ()
requestStorePigment pid p = Free (StorePigmentRequest pid p Pure)

requestUpdatePigment :: ID -> Pigment -> PigmentsStoreApiL ()
requestUpdatePigment pid p = Free (UpdatePigmentRequest pid p Pure)

requestRemovePigment :: ID -> PigmentsStoreApiL ()
requestRemovePigment pid = Free (RemovePigmentRequest pid Pure)


type PigmentsStoreEventL = Free PigmentsStoreEventF

data PigmentsStoreEventF next
  = PigmentLoaded ID Pigment (() -> next)
  | LoadPigmentFailure ID Error (() -> next)
  | PigmentsLoaded PigmentsMap (() -> next)
  | LoadPigmentsFailure Error (() -> next)
  | PigmentStored ID Pigment (() -> next)
  | StorePigmentFailure ID Pigment Error (() -> next)
  
instance Functor PigmentsStoreEventF where
  fmap g (PigmentLoaded pid p next) = PigmentLoaded pid p (g . next)
  fmap g (LoadPigmentFailure pid err next) = LoadPigmentFailure pid err (g . next)
  fmap g (PigmentsLoaded ps next) = PigmentsLoaded ps (g . next)
  fmap g (LoadPigmentsFailure err next) = LoadPigmentsFailure err (g . next)
  fmap g (PigmentStored pid p next) = PigmentStored pid p (g . next)
  fmap g (StorePigmentFailure pid p err next) = StorePigmentFailure pid p err (g . next)

pigmentLoaded :: ID -> Pigment -> PigmentsStoreEventL ()
pigmentLoaded pid p = Free (PigmentLoaded pid p Pure)

loadPigmentFailure :: ID -> Error -> PigmentsStoreEventL ()
loadPigmentFailure pid err = Free (LoadPigmentFailure pid err Pure)

pigmentsLoaded :: PigmentsMap -> PigmentsStoreEventL ()
pigmentsLoaded ps = Free (PigmentsLoaded ps Pure)

loadPigmentsFailure :: Error -> PigmentsStoreEventL ()
loadPigmentsFailure err = Free (LoadPigmentsFailure err Pure)

pigmentStored :: ID -> Pigment -> PigmentsStoreEventL ()
pigmentStored pid p = Free (PigmentStored pid p Pure) 

storePigmentFailure :: ID -> Pigment -> Error -> PigmentsStoreEventL ()
storePigmentFailure pid p err = Free (StorePigmentFailure pid p err Pure)
