{-# LANGUAGE BlockArguments #-}
module Data.File.Pigments.Store
  ( mkFilePigmentsStore
  , fileGetPigments
  , fileGetPigment
  , fileAddPigment
  , fileModifyPigment
  , fileRemovePigment
  ) where

import Common.Except (liftEither)
import Common.Result (Result, AppError(..))
import Control.Monad.Trans.Except (ExceptT(..), runExceptT)
import Data.File.Utils (fRead, fWrite)
import Core.Pigments.Domain
  ( Pigment
  , GetPigments
  , GetPigment
  , AddPigment
  , ModifyPigment
  , RemovePigment
  , PigmentExists
  , PigmentsStore(..)
  , PigmentsMap
  , deletePigment
  , insertPigment
  , lookupPigment
  , updatePigment
  )
import Text.Read (readEither)

mkFilePigmentsStore :: FilePath -> PigmentsStore
mkFilePigmentsStore fp =
  PigmentsStore
    (fileGetPigments   fp)
    (fileGetPigment    fp)
    (fileAddPigment    fp)
    (fileModifyPigment fp)
    (fileRemovePigment fp)
    (filePigmentExists fp)

fileGetPigments :: FilePath -> GetPigments
fileGetPigments fp = runExceptT do
  psData <- ExceptT (fRead fp)
  liftEither (mapToAppError (readEither psData :: Either String PigmentsMap))

fileGetPigment :: FilePath -> GetPigment
fileGetPigment fp id = runExceptT do
  ps <- ExceptT (fileGetPigments fp)
  p  <- liftEither (lookupPigment id ps)
  return (id, p)

fileAddPigment :: FilePath -> AddPigment
fileAddPigment fp id m = runExceptT do
  ps  <- ExceptT (fileGetPigments fp)
  ps' <- liftEither (insertPigment id m ps)
  ExceptT (writePigments fp ps')

fileModifyPigment :: FilePath -> ModifyPigment
fileModifyPigment fp id m = runExceptT do
  ps  <- ExceptT (fileGetPigments fp)
  ps' <- liftEither (updatePigment id m ps)
  ExceptT (writePigments fp ps')

fileRemovePigment :: FilePath -> RemovePigment
fileRemovePigment fp id = runExceptT do
  ps  <- ExceptT (fileGetPigments fp)
  ps' <- liftEither (deletePigment id ps)
  ExceptT (writePigments fp ps')

filePigmentExists :: FilePath -> PigmentExists
filePigmentExists fp id = do
  eps <- fileGetPigments fp
  case eps of
    Left  e  -> return (Left e)
    Right ps ->
      case lookupPigment id ps of
        Left  _ -> return (Right False)
        Right _ -> return (Right True)
      
writePigments :: FilePath -> PigmentsMap -> IO (Result ())
writePigments fp ps = do
  eRes <- fWrite fp (show ps)
  case eRes of
    Left  e -> return (Left e)
    Right _ -> return (Right ())

mapToAppError :: Either String PigmentsMap -> Either AppError PigmentsMap
mapToAppError (Left  s) = Left (IOError s)
mapToAppError (Right x) = Right x
