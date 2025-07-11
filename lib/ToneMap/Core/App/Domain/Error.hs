module ToneMap.Core.App.Domain.Error
  ( Error(..) ) where

import qualified ToneMap.Core.Pigments.Domain.Error as P ( PigmentsError )

data Error
  = ResourceNotFound String
  | InvalidInput String
  | IOError String
  | UnhandledEvent           -- TODO - Add Event Parameter to UnhandledEvent constructor
  | PigmentsError P.PigmentsError
  deriving (Eq,Read,Show)
