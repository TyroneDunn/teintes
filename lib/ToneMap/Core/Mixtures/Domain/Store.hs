module Core.Mixtures.Domain.Store where

import Core.Mixtures.Domain.Mixture (Mixture)
import Core.Mixtures.Domain.Map (MixtureMap)
import Common.ID (ID)
import Common.Result (Result)

data MixturesStore =
  MixturesStore
    { msGetMixtures   :: GetMixtures
    , msGetMixture    :: GetMixture
    , msAddMixture    :: AddMixture
    , msModifyMixture :: ModifyMixture
    , msRemoveMixture :: RemoveMixture
    , msMixtureExists :: MixtureExists
    }

type GetMixtures   = IO (Result MixtureMap)
type GetMixture    = ID -> IO (Result (ID, Mixture))
type AddMixture    = ID -> Mixture -> IO (Result ())
type ModifyMixture = ID -> Mixture -> IO (Result ())
type RemoveMixture = ID -> IO (Result ())
type MixtureExists = ID -> IO (Result Bool)
-- TODO - define AppendMixtureUnit to Mixture
