module ToneMap.Core.App.Event
  ( Event(..)
  , Description(..)
  , Domain(..)
  , module ToneMap.Core.App.Event.Payload
  ) where

import ToneMap.Core.App.Domain (Domain(..))
import ToneMap.Core.App.Event.Payload

import qualified Data.Map as M

data Event = Event
  { getEventDescription :: Description
  , getEventPayload     :: Payload
  }
  deriving (Show,Read)

data Description = Description Domain String
  deriving (Show,Read)
 
-- sample data
e1 :: Event
e1 = Event (Description App "Stub") (Payload M.empty)
-- TODO - remove sample data
