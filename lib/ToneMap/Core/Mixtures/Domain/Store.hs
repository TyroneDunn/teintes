module ToneMap.Core.Mixtures.Domain.Store where

import ToneMap.Core.Mixtures.Domain.Mixture ( Mixture )
import ToneMap.Core.Mixtures.Domain.Map ( MixturesMap )
import ToneMap.Core.App.Domain ( ID, Result )

data MixturesStore
  = MixturesStore
    { msGetMixtures   :: GetMixtures
    , msGetMixture    :: GetMixture
    , msAddMixture    :: AddMixture
    , msModifyMixture :: ModifyMixture
    , msRemoveMixture :: RemoveMixture
    , msMixtureExists :: MixtureExists
    }

type GetMixtures   = IO (Result MixturesMap)
type GetMixture    = ID -> IO (Result (ID, Mixture))
type AddMixture    = ID -> Mixture -> IO (Result ())
type ModifyMixture = ID -> Mixture -> IO (Result ())
type RemoveMixture = ID -> IO (Result ())
type MixtureExists = ID -> IO (Result Bool)
-- TODO - define AppendMixtureUnit to Mixture
