module ToneMap.Common.Function ((|>)) where

import Data.Function ((&))

(|>) :: a -> (a -> b) -> b
(|>) = (&)
