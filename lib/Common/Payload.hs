module Common.Payload
  ( Payload(..)
  , Key(..)
  , Value(..)
  , mkPayload
  , empty
  , singleton
  ) where

import Data.Map (Map, fromList)
import qualified Data.Map as M (empty, singleton)

newtype Payload = Payload (Map Key Value)
  deriving (Eq,Show,Read)

newtype Key = Key String
  deriving (Eq,Ord,Show,Read)

newtype Value = Value String
  deriving (Eq,Show,Read)

mkPayload :: [(String,String)] -> Payload
mkPayload kvs = Payload (fromList kvs')
  where kvs' = map (\(k,v) -> (Key k, Value v)) kvs

empty :: Payload
empty = Payload M.empty

singleton :: String -> String -> Payload
singleton k v = Payload (M.singleton (Key k) (Value v))
