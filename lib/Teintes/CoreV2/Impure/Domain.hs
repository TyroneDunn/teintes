module Teintes.CoreV2.Impure.Domain where

import Teintes.CoreV2.App ( ID )
import Data.List.NonEmpty ( NonEmpty )

-- TODO - Define Non-Recursive definition invariant
--        ie. an impure tone cannot contain a component of itself


data ImpureTone = ImpureTone ID Components
    deriving (Eq,Show,Read)

type Components = NonEmpty Component

data Component = Component Proportion ID
    deriving (Eq,Show,Read)

type Proportion = Int

{-
simplify :: ImpureTone -> ImpureTone
simplify [] = []
simplify ms = m' : simplify rest
  where
    mut  = muType (head ms)
    same = filter (\x -> muType x == mut) ms
    rest = filter (\x -> muType x /= mut) ms
    q    = sum (map muQuantity same)
    m'   = MixtureUnit mut q
-}
