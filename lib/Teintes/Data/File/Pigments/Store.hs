{-# LANGUAGE BlockArguments #-}
module Teintes.Data.File.Pigments.Store
  ( mkFilePigmentsStore
  , fileGetPigments
  , fileGetPigment
  , fileAddPigment
  , fileModifyPigment
  , fileRemovePigment
  , filePigmentExists
  ) where

import Teintes.Core.App.Domain ( Result, Error(..) )
import Teintes.Data.File.IO
import Teintes.Core.Pigments.Domain
import Control.Monad.Except ( liftEither )
import Control.Monad.Trans.Except ( ExceptT(..), runExceptT )
import Text.Read ( readEither )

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
  liftEither (mapToError (readEither psData :: Either String PigmentsMap))

fileGetPigment :: FilePath -> GetPigment
fileGetPigment fp id = runExceptT do
  ps <- ExceptT (fileGetPigments fp)
  p  <- liftEither (lookupPigment id ps)
  return (id, p)

fileAddPigment :: FilePath -> AddPigment
fileAddPigment fp id m = runExceptT do
  ps  <- ExceptT (fileGetPigments fp)
  ps' <- pure (insertPigment id m ps)
  case ps' of
    Right ps'' -> ExceptT (writePigments fp ps'')
    Left err -> liftEither (Left err)

fileModifyPigment :: FilePath -> ModifyPigment
fileModifyPigment fp id m = runExceptT do
  ps  <- ExceptT (fileGetPigments fp)
  ps' <- pure (updatePigment id m ps)
  case ps' of
    Right ps'' -> ExceptT (writePigments fp ps'')
    Left err -> liftEither (Left err)

fileRemovePigment :: FilePath -> RemovePigment
fileRemovePigment fp id = runExceptT do
  ps  <- ExceptT (fileGetPigments fp)
  ps' <- pure (deletePigment id ps)
  case ps' of
    Right ps'' -> ExceptT (writePigments fp ps'')
    Left err -> liftEither (Left err)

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

mapToError :: Either String PigmentsMap -> Either Error PigmentsMap
mapToError (Left  s) = Left (IOError s)
mapToError (Right x) = Right x
