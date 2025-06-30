module Common.Result where

data AppError
  = NotFound     String
  | InvalidInput String
  | IOError      String
  | UnhandledEvent
  deriving (Show)

type Result a = Either AppError a
failure :: AppError -> Result a
failure e = Left e

success :: a -> Result a
success x = Right x
