module ToneMap.Core.App.Domain.Error
  ( Error(..) ) where

data Error
  = ResourceNotFound String
  | InvalidInput String
  | IOError String
  | UnhandledEvent           -- TODO - Add Event Parameter to UnhandledEvent constructor
  deriving (Eq,Read,Show)
