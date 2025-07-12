module ToneMap.Core.Mixtures.Language.Event where

import ToneMap.Core.App.Domain ( Error, ID, StoreSchema(..) )
import ToneMap.Core.Mixtures.Domain ( Mixture, MixturesMap )
import Control.Monad.Free ( Free(..) )

data MixturesStoreDeclarationF next = DeclareStore StoreSchema (() -> next)

instance Functor MixturesStoreDeclarationF where
  fmap g (DeclareStore schema next) = DeclareStore schema (g . next)

type MixturesStoreDeclarationL = Free MixturesStoreDeclarationF

declareMixturesFileStore :: FilePath -> MixturesStoreDeclarationL ()
declareMixturesFileStore filePath = Free (DeclareStore (FileStoreSchema filePath) Pure)


data MixturesStoreApiF next
  = LoadMixturesRequest (() -> next)
  | LoadMixtureRequest ID (() -> next)
  | StoreMixtureRequest ID Mixture (() -> next)

instance Functor MixturesStoreApiF where
  fmap g (LoadMixturesRequest next) = LoadMixturesRequest (g . next)
  fmap g (LoadMixtureRequest mid next) = LoadMixtureRequest mid (g . next)
  fmap g (StoreMixtureRequest mid m next) = StoreMixtureRequest mid m (g . next)

type MixturesStoreApiL = Free MixturesStoreApiF

requestLoadMixtures :: MixturesStoreApiL ()
requestLoadMixtures = Free (LoadMixturesRequest Pure)

requestLoadMixture :: ID -> MixturesStoreApiL ()
requestLoadMixture mid = Free (LoadMixtureRequest mid Pure)

requestStoreMixture :: ID -> Mixture -> MixturesStoreApiL ()
requestStoreMixture mid m = Free (StoreMixtureRequest mid m Pure)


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

type MixturesStoreEventL = Free MixturesStoreEventF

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
