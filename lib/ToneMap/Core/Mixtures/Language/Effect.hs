module ToneMap.Core.Mixtures.Language.Effect where

import ToneMap.Core.App.Domain ( ID, Result, StoreSchema, Error )
import ToneMap.Core.Mixtures.Domain
import Control.Monad.Free ( Free(..) )
import Data.Either.Validation

type MixturesStoreControlL = Free MixturesStoreControlF

data MixturesStoreControlF next
  = LoadMixtures (Result MixturesMap -> next)
  | LoadMixture ID (Result Mixture -> next)
  | StoreMixture ID Mixture (Result () -> next)
  | RemoveMixture ID (Result () -> next)
  | ShowMixture ID Mixture (() -> next)
  | ShowMixtures MixturesMap (() -> next)
  | AppendMixtureUnit ID MixtureUnit (Result () -> next)
  | CheckMixtureExists ID (Validation [Error] Bool -> next)
  | MixturesDependOnMixture ID (Validation [Error] Bool -> next)
  | MixturesDependOnPigment ID (Validation [Error] Bool -> next)

instance Functor MixturesStoreControlF where
  fmap g (LoadMixtures next) = LoadMixtures (g . next)
  fmap g (LoadMixture mid next) = LoadMixture mid (g . next)
  fmap g (StoreMixture mid m next) = StoreMixture mid m (g . next)
  fmap g (RemoveMixture mid next) = RemoveMixture mid (g . next)
  fmap g (ShowMixture mid m next) = ShowMixture mid m (g . next)
  fmap g (ShowMixtures ms next) = ShowMixtures ms (g . next)
  fmap g (AppendMixtureUnit mid mu next) = AppendMixtureUnit mid mu (g . next)
  fmap g (CheckMixtureExists mid next) = CheckMixtureExists mid (g . next)
  fmap g (MixturesDependOnMixture mid next) = MixturesDependOnMixture mid (g . next)
  fmap g (MixturesDependOnPigment mid next) = MixturesDependOnPigment mid (g . next)

loadMixtures :: MixturesStoreControlL (Result MixturesMap)
loadMixtures = Free (LoadMixtures Pure)

loadMixture :: ID -> MixturesStoreControlL (Result Mixture)
loadMixture mid = Free (LoadMixture mid Pure)

storeMixture :: ID -> Mixture -> MixturesStoreControlL (Result ())
storeMixture mid m = Free (StoreMixture mid m Pure)

removeMixture :: ID -> MixturesStoreControlL (Result ())
removeMixture mid = Free (RemoveMixture mid Pure)

showMixture :: ID -> Mixture -> MixturesStoreControlL ()
showMixture mid m = Free (ShowMixture mid m Pure)

showMixtures :: MixturesMap -> MixturesStoreControlL ()
showMixtures ms = Free (ShowMixtures ms Pure)

appendMixtureUnit :: ID -> MixtureUnit -> MixturesStoreControlL (Result ())
appendMixtureUnit mid mu = Free (AppendMixtureUnit mid mu Pure) 

checkMixtureExists :: ID -> MixturesStoreControlL (Validation [Error] Bool)
checkMixtureExists mid = Free (CheckMixtureExists mid Pure)

mixturesDependOnMixture :: ID -> MixturesStoreControlL (Validation [Error] Bool)
mixturesDependOnMixture mid = Free (MixturesDependOnMixture mid Pure)

mixturesDependOnPigment :: ID -> MixturesStoreControlL (Validation [Error] Bool)
mixturesDependOnPigment mid = Free (MixturesDependOnPigment mid Pure)
