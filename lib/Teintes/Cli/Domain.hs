module Teintes.Cli.Domain where

import Teintes.Core.Mixtures ( MixtureUnitType )

data Command
  = Init
  | Add Resource
  | Remove ResourceId
  | Update Resource
  | Show ShowResourceArgs 
  deriving (Read,Show)

data Resource
  = Pigment PigmentArgs
  | Mixture MixtureArgs
  | MixtureUnit MixtureUnitArgs
  | Colour ColourArgs
  deriving (Read,Show)

data ResourceId
  = ColourId String
  | MixtureId String
  | PigmentId String
  deriving (Read,Show)

data ColourArgs
  = PureArgs   { cid :: String, pigmentId :: String }
  | ImpureArgs { cid :: String, mixtureId :: String }
  deriving (Read,Show)

data MixtureArgs = MixtureArgs
  { mid :: String }
  deriving (Read,Show)

data MixtureUnitArgs = MixtureUnitArgs
  { targetId :: String
  , unitType :: String
  , unitId   :: String
  , quantity :: Int }
  deriving (Read,Show)

data PigmentArgs = PigmentArgs
  { pid          :: String
  , name         :: String
  , code         :: String
  , manufacturer :: String
  , series       :: String }
  deriving (Read,Show)

data ShowResourceArgs
  = ShowColoursArgs -- filter, sort, page, ...
  | ShowColourArgs { id :: String }
  | ShowMixturesArgs -- filter, sort, page, ...
  | ShowMixtureArgs { id :: String }
  | ShowPigmentsArgs -- filter, sort, page, ...
  | ShowPigmentArgs  { id :: String }
  deriving (Read,Show)
