module ToneMap.Cli.Domain where

data Command
  = Init
  | Add Resource
  | Remove Resource
  | Update Resource
  | Show Resource -- filter, sort, page, ...
  deriving (Read,Show)

data Resource = Pigment | Mixture | Colour
  deriving (Read,Show)
