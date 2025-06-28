module Common.Payload
  ( Payload(..)
  , Key(..)
  , Value(..)
  ) where

import Data.Map (Map)

newtype Payload = Payload (Map Key Value)
  deriving (Eq,Show,Read)

newtype Key = Key String
  deriving (Eq,Ord,Show,Read)

newtype Value = Value String
  deriving (Eq,Show,Read)
