module Teintes.Core.App.Domain.Model
  ( Model(..), initialModel ) where

-- todo - Improve Model data type naming
--          suggestions: State, AppState, ...
data Model
  = Model
  deriving (Eq, Show)
{-  { statusMessage  :: String
  , errorMessage   :: String
  , routeModel     :: RouteModel
  , inspectorModel :: InspectorModel
  }
  deriving (Show,Read)
-}

data RouteModel = Home HomeModel
  deriving (Show,Read)

data HomeModel = HomeModel
  deriving (Show,Read)

data InspectorModel = InspectorModel
  { headline :: String
  , body     :: String
  }
  deriving (Show,Read)

initialModel :: Model
initialModel = Model
