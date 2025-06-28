module Common.Payload
  ( Payload(..)
  , Key(..)
  , Value(..)
  , mkPayload
  ) where

import Data.Map (Map, fromList)

newtype Payload = Payload (Map Key Value)
  deriving (Eq,Show,Read)

newtype Key = Key String
  deriving (Eq,Ord,Show,Read)

newtype Value = Value String
  deriving (Eq,Show,Read)

mkPayload :: [(String,String)] -> Payload
mkPayload kvs = Payload (fromList kvs')
  where kvs' = map (\(k,v) -> (Key k, Value v)) kvs
