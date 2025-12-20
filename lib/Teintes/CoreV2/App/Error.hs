module Teintes.CoreV2.App.Error where

data Error
  = ResourceNotFound String
  | ResourceAlreadyExists String
  | DependencyError String
  | InvalidInput String
  | IOError String
  deriving (Eq,Read,Show)
