module Teintes.Core.App.Error where

data Error
  = ResourceNotFound String
  | ResourceAlreadyExists String
  | InvalidInput String
  | IOError String
  deriving (Eq,Read,Show)
