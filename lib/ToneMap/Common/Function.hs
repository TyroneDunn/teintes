module ToneMap.Common.Function ((&))

import Data.Function ((&))

(|>) :: a -> (a -> b) -> b
(|>) = (&)
