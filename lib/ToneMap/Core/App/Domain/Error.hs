module ToneMap.Core.App.Domain.Error where

data Error
  = ResourceNotFound String
  | InvalidInput String
  | IOError String
  | UnhandledEvent
  deriving (Read,Show)
