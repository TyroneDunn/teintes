module Core.Mixtures.Domain.Mixture where

import Common.ID (ID)

type Mixture = [MixtureUnit]

data MixtureUnitType
  = MUPigment ID
  | MUMixture ID
  deriving (Eq,Show,Read)

getMUTypeID :: MixtureUnitType -> ID
getMUTypeID (MUPigment id) = id
getMUTypeID (MUMixture id) = id

data MixtureUnit =
  MixtureUnit
    { muType     :: MixtureUnitType
    , muQuantity :: Int
    }
  deriving (Eq,Show,Read)

simplify :: Mixture -> Mixture
simplify [] = []
simplify ms = m' : simplify rest
  where
    mut  = muType (head ms)
    same = filter (\x -> muType x == mut) ms
    rest = filter (\x -> muType x /= mut) ms
    q    = sum (map muQuantity same)
    m'   = MixtureUnit mut q
