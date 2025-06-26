module Core.App.Env
  ( Env(..)
  , AppMetadata(..)
  ) where

import Core.Colours.Domain (ColoursStore)
import Core.Mixtures.Domain (MixturesStore)
import Core.Pigments.Domain (PigmentsStore)

data Env =
  Env
    { envMetadata      :: AppMetadata
    , envColoursStore  :: ColoursStore
    , envMixturesStore :: MixturesStore
    , envPigmentsStore :: PigmentsStore
    }

data AppMetadata =
  AppMetadata
    { amProjectName :: String
    , amVersion :: String
    }
  deriving (Eq, Show, Read)
