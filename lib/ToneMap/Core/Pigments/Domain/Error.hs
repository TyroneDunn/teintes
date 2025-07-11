module ToneMap.Core.Pigments.Domain.Error where

type Message = String

data PigmentsError
  = PigmentNotFound Message
  | PigmentAlreadyExists Message
  deriving (Eq,Show,Read)

pigmentNotFound :: Message -> PigmentsError
pigmentNotFound = PigmentNotFound

pigmentAlreadyExists :: Message -> PigmentsError
pigmentAlreadyExists = PigmentAlreadyExists
