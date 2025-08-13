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
  | ShowMixture Mixture (() -> next)
  | ShowMixtures MixturesMap (() -> next)
  | AppendMixtureUnit ID MixtureUnit (Result () -> next)
  | CheckMixtureExists ID (Validation [Error] Bool -> next)
  | MixturesDependOnMixture ID (Validation [Error] Bool -> next)
  | MixturesDependOnPigment ID (Validation [Error] Bool -> next)

instance Functor MixturesStoreControlF where
  fmap g (LoadMixtures next) = LoadMixtures (g . next)
  fmap g (LoadMixture pid next) = LoadMixture pid (g . next)
  fmap g (StoreMixture pid p next) = StoreMixture pid p (g . next)
  fmap g (RemoveMixture pid next) = RemoveMixture pid (g . next)
  fmap g (ShowMixture p next) = ShowMixture p (g . next)
  fmap g (ShowMixtures ps next) = ShowMixtures ps (g . next)
  fmap g (AppendMixtureUnit mid mu next) = AppendMixtureUnit mid mu (g . next)
  fmap g (CheckMixtureExists mid next) = CheckMixtureExists mid (g . next)
  fmap g (MixturesDependOnMixture mid next) = MixturesDependOnMixture mid (g . next)
  fmap g (MixturesDependOnPigment pid next) = MixturesDependOnPigment pid (g . next)

loadMixtures :: MixturesStoreControlL (Result MixturesMap)
loadMixtures = Free (LoadMixtures Pure)

loadMixture :: ID -> MixturesStoreControlL (Result Mixture)
loadMixture pid = Free (LoadMixture pid Pure)

storeMixture :: ID -> Mixture -> MixturesStoreControlL (Result ())
storeMixture pid p = Free (StoreMixture pid p Pure)

removeMixture :: ID -> MixturesStoreControlL (Result ())
removeMixture pid = Free (RemoveMixture pid Pure)

showMixture :: Mixture -> MixturesStoreControlL ()
showMixture p = Free (ShowMixture p Pure)

showMixtures :: MixturesMap -> MixturesStoreControlL ()
showMixtures ps = Free (ShowMixtures ps Pure)

appendMixtureUnit :: ID -> MixtureUnit -> MixturesStoreControlL (Result ())
appendMixtureUnit mid mu = Free (AppendMixtureUnit mid mu Pure) 

checkMixtureExists :: ID -> MixturesStoreControlL (Validation [Error] Bool)
checkMixtureExists mid = Free (CheckMixtureExists mid Pure)

mixturesDependOnMixture :: ID -> MixturesStoreControlL (Validation [Error] Bool)
mixturesDependOnMixture mid = Free (MixturesDependOnMixture mid Pure)

mixturesDependOnPigment :: ID -> MixturesStoreControlL (Validation [Error] Bool)
mixturesDependOnPigment pid = Free (MixturesDependOnPigment pid Pure)
