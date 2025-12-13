module Teintes.Core.Mixtures.Mixture where

import Teintes.Core.App ( ID )

type Mixture = [MixtureUnit]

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

simplify :: Mixture -> Mixture
simplify [] = []
simplify ms = m' : simplify rest
  where
    mut  = muType (head ms)
    same = filter (\x -> muType x == mut) ms
    rest = filter (\x -> muType x /= mut) ms
    q    = sum (map muQuantity same)
    m'   = MixtureUnit mut q
