module Teintes.Core.App.Domain.Error
  ( Error(..) ) where

data Error
  = ResourceNotFound String
  | ResourceAlreadyExists String
  | InvalidInput String
  | IOError String
  | UnhandledEvent -- TODO - Add Event Parameter to UnhandledEvent constructor. Actully, this shouldn't even exist.
  deriving (Eq,Read,Show)
