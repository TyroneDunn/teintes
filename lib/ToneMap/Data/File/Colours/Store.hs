{-# LANGUAGE BlockArguments #-}
module Data.File.Colours.Store
  ( mkFileColoursStore
  , fileGetColours
  , fileGetColour
  , fileAddColour
  , fileModifyColour
  , fileRemoveColour
  ) where

import Common.Except (liftEither)
import Common.Result (Result, AppError(..))
import Control.Monad.Trans.Except (ExceptT(..), runExceptT)
import Control.Monad.Except (throwError)
import Data.File.Utils (fRead, fWrite)
import Core.Colours.Domain
  ( Colour
  , ColoursStore(..)
  , GetColours
  , GetColour
  , AddColour
  , ModifyColour
  , RemoveColour
  , ColourExists
  , ColoursMap
  , deleteColour
  , insertColour
  , lookupColour
  , updateColour
  )
import Text.Read (readEither)

mkFileColoursStore :: FilePath -> ColoursStore
mkFileColoursStore fp =
  ColoursStore
    (fileGetColours   fp)
    (fileGetColour    fp)
    (fileAddColour    fp)
    (fileModifyColour fp)
    (fileRemoveColour fp)
    (fileColourExists fp)  

fileGetColours :: FilePath -> GetColours
fileGetColours fp = runExceptT do
  csData <- ExceptT (fRead fp)
  let eCm = (readEither csData :: Either String ColoursMap)
  case eCm of
    Left e   -> throwError (IOError e)
    Right cm -> return cm

fileGetColour :: FilePath -> GetColour
fileGetColour fp id = runExceptT do
  cs <- ExceptT (fileGetColours fp)
  c  <- liftEither (lookupColour id cs)
  return (id, c)

fileAddColour :: FilePath -> AddColour
fileAddColour fp id m = runExceptT do
  cs  <- ExceptT (fileGetColours fp)
  cs' <- liftEither (insertColour id m cs)
  ExceptT (writeColours fp cs')
 
fileModifyColour :: FilePath -> ModifyColour
fileModifyColour fp id m = runExceptT do
  cs  <- ExceptT (fileGetColours fp)
  cs' <- liftEither (updateColour id m cs)
  ExceptT (writeColours fp cs')

fileRemoveColour :: FilePath -> RemoveColour
fileRemoveColour fp id = runExceptT do
  cs  <- ExceptT (fileGetColours fp)
  cs' <- liftEither (deleteColour id cs)
  ExceptT (writeColours fp cs')

fileColourExists :: FilePath -> ColourExists
fileColourExists fp id = do
  ecs <- fileGetColours fp
  case ecs of
    Left  e  -> return (Left e)
    Right cs ->
      case lookupColour id cs of
        Left  _ -> return (Right False)
        Right _ -> return (Right True)

writeColours :: FilePath -> ColoursMap -> IO (Result ())
writeColours fp cs = do
  eRes <- fWrite fp (show cs)
  case eRes of
    Left  e -> return (Left e)
    Right _ -> return (Right ())
