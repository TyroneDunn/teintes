{-# LANGUAGE GADTs #-}
module ToneMap.Core.Mixtures.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID, StoreSchema(..) )
import ToneMap.Core.Mixtures.Domain ( Mixture, MixtureUnit, MixturesMap )
import Control.Monad.Free ( Free(..) )

type MixturesStoreL = Free MixturesStoreF

data MixturesStoreF next
  = forall a. ParseMixturesStoreConfiguration (MixturesStoreConfigurationL a) (a -> next)
  | forall a. ParseMixturesStoreApi (MixturesStoreApiL a) (a -> next)
  | forall a. ParseMixturesStoreEvent (MixturesStoreEventL a) (a -> next)

instance Functor MixturesStoreF where
  fmap g (ParseMixturesStoreConfiguration script next) = ParseMixturesStoreConfiguration script (g . next)
  fmap g (ParseMixturesStoreApi script next) = ParseMixturesStoreApi script (g . next)
  fmap g (ParseMixturesStoreEvent script next) = ParseMixturesStoreEvent script (g . next)

parseMixturesStoreConfiguration :: MixturesStoreConfigurationL a -> MixturesStoreL a
parseMixturesStoreConfiguration script = Free (ParseMixturesStoreConfiguration script Pure) 

parseMixturesStoreApi :: MixturesStoreApiL a -> MixturesStoreL a
parseMixturesStoreApi script = Free (ParseMixturesStoreApi script Pure)

parseMixturesStoreEvent :: MixturesStoreEventL a -> MixturesStoreL a
parseMixturesStoreEvent script = Free (ParseMixturesStoreEvent script Pure)


type MixturesStoreConfigurationL = Free MixturesStoreConfigurationF

data MixturesStoreConfigurationF next = ConfigStore StoreSchema (() -> next)

instance Functor MixturesStoreConfigurationF where
  fmap g (ConfigStore schema next) = ConfigStore schema (g . next)


configMixturesFileStore :: FilePath -> MixturesStoreConfigurationL ()
configMixturesFileStore filePath = Free (ConfigStore (FileStoreSchema filePath) Pure)


type MixturesStoreApiL = Free MixturesStoreApiF

data MixturesStoreApiF next
  = ShowMixturesRequest (() -> next)
  | ShowMixtureRequest ID (() -> next)
  | StoreMixtureRequest ID Mixture (() -> next)
  | AppendMixtureUnitRequest ID MixtureUnit (() -> next)
  | RemoveMixtureRequest ID (() -> next)

instance Functor MixturesStoreApiF where
  fmap g (ShowMixturesRequest next) = ShowMixturesRequest (g . next)
  fmap g (ShowMixtureRequest mid next) = ShowMixtureRequest mid (g . next)
  fmap g (StoreMixtureRequest mid m next) = StoreMixtureRequest mid m (g . next)
  fmap g (AppendMixtureUnitRequest mid mu next) = AppendMixtureUnitRequest mid mu (g . next)
  fmap g (RemoveMixtureRequest mid next) = RemoveMixtureRequest mid (g . next)

requestShowMixtures :: MixturesStoreApiL ()
requestShowMixtures = Free (ShowMixturesRequest Pure)

requestShowMixture :: ID -> MixturesStoreApiL ()
requestShowMixture mid = Free (ShowMixtureRequest mid Pure)

requestStoreMixture :: ID -> Mixture -> MixturesStoreApiL ()
requestStoreMixture mid m = Free (StoreMixtureRequest mid m Pure)

requestAppendMixtureUnit :: ID -> MixtureUnit -> MixturesStoreApiL ()
requestAppendMixtureUnit mid mu = Free (AppendMixtureUnitRequest mid mu Pure)

requestRemoveMixture :: ID -> MixturesStoreApiL ()
requestRemoveMixture mid = Free (RemoveMixtureRequest mid Pure)


type MixturesStoreEventL = Free MixturesStoreEventF

data MixturesStoreEventF next
  = MixturesLoaded MixturesMap (() -> next)
  | LoadMixturesFailure Error (() -> next)
  | MixtureLoaded ID Mixture (() -> next)
  | LoadMixtureFailure ID Error (() -> next)
  | MixtureStored ID Mixture (() -> next)
  | StoreMixtureFailure ID Mixture Error (() -> next)

instance Functor MixturesStoreEventF where
  fmap g (MixturesLoaded ms next) = MixturesLoaded ms (g . next)
  fmap g (LoadMixturesFailure err next) = LoadMixturesFailure err (g . next)
  fmap g (MixtureLoaded mid m next) = MixtureLoaded mid m (g . next)
  fmap g (LoadMixtureFailure mid err next) = LoadMixtureFailure mid err (g . next)
  fmap g (MixtureStored mid m next) = MixtureStored mid m (g . next)
  fmap g (StoreMixtureFailure mid m err next) = StoreMixtureFailure mid m err (g . next)

mixturesLoaded :: MixturesMap -> MixturesStoreEventL ()
mixturesLoaded ms = Free (MixturesLoaded ms Pure)

loadMixturesFailure :: Error -> MixturesStoreEventL ()
loadMixturesFailure err = Free (LoadMixturesFailure err Pure)

mixtureLoaded :: ID -> Mixture -> MixturesStoreEventL ()
mixtureLoaded mid m = Free (MixtureLoaded mid m Pure)

loadMixtureFailure :: ID -> Error -> MixturesStoreEventL ()
loadMixtureFailure mid err = Free (LoadMixtureFailure mid err Pure)

mixtureStored :: ID -> Mixture -> MixturesStoreEventL ()
mixtureStored mid m = Free (MixtureStored mid m Pure)

storeMixtureFailure :: ID -> Mixture -> Error -> MixturesStoreEventL ()
storeMixtureFailure mid m err = Free (StoreMixtureFailure mid m err Pure)
