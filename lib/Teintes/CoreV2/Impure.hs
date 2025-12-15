module Teintes.CoreV2.Impure where

import Teintes.CoreV2.App ( ID )
import Data.List.NonEmpty

data ImpureTone = ImpureTone ID Components
type Components = NonEmpty Component
data Component  = Component Proportion ID
type Proportion = Int


{-
type ImpureTone = [MixtureUnit]

data MixtureUnitType
  = MUPigment ID
  | MUMixture ID
  deriving (Eq,Ord,Read,Show)

getMUTypeID :: MixtureUnitType -> ID
getMUTypeID (MUPigment pid) = pid
getMUTypeID (MUMixture mid) = mid

-- TODO - Improve naming. Perhaps, Component
data MixtureUnit
  = MixtureUnit { muType     :: MixtureUnitType
                , muQuantity :: Int }
  deriving (Read,Show)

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
