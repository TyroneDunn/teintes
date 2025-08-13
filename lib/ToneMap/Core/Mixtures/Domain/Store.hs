module ToneMap.Core.Mixtures.Domain.Store where

import ToneMap.Core.Mixtures.Domain.Mixture ( Mixture, MixtureUnit )
import ToneMap.Core.Mixtures.Domain.Map ( MixturesMap )
import ToneMap.Core.App.Domain ( ID, Result )

data MixturesStore
  = MixturesStore
    { msGetMixtures       :: GetMixtures
    , msGetMixture        :: GetMixture
    , msAddMixture        :: AddMixture
    , msModifyMixture     :: ModifyMixture
    , msRemoveMixture     :: RemoveMixture
    , msMixtureExists     :: MixtureExists
    , msAppendMixtureUnit :: AppendMixtureUnit }

type GetMixtures       = IO (Result MixturesMap)
type GetMixture        = ID -> IO (Result (ID, Mixture))
type AddMixture        = ID -> Mixture -> IO (Result ())
type ModifyMixture     = ID -> Mixture -> IO (Result ())
type RemoveMixture     = ID -> IO (Result ())
type MixtureExists     = ID -> IO (Result Bool)
type AppendMixtureUnit = ID -> MixtureUnit -> IO (Result ())
