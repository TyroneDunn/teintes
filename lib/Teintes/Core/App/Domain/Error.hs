module Teintes.Core.App.Domain.Error where

data Error
  = ResourceNotFound String
  | ResourceAlreadyExists String
  | InvalidInput String
  | IOError String
  deriving (Eq,Read,Show)
