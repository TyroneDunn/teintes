module ToneMap.Core.App.Event where
{-  ( Event(..)
  , Domain(..)
  ) where
-}
import ToneMap.Core.App.Domain (Domain(..))
import Common.Payload
import Common.Description

import qualified Data.Map as M

data Event = Event
  { getEventDomain      :: Domain
  , getEventDescription :: Description
  , getEventPayload     :: Payload
  }
  deriving (Show,Read)

 
-- sample data
e1 :: Event
e1 = Event App "Stub" (Payload M.empty)
e2 = Event Pigments "Get Pigments" (Payload M.empty)
e3 = Event Pigments "Stub" (Payload M.empty)
-- TODO - remove sample data
