module ToneMap.Core.App.Domain.Error
  ( Error(..) ) where

data Error
  = ResourceNotFound String
  | InvalidInput String
  | IOError String
  | UnhandledEvent
  deriving (Eq,Read,Show)
