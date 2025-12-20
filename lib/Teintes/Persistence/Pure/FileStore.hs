{-# LANGUAGE BlockArguments #-}
module Teintes.Persistence.Pure.FileStore
  ( mkFilePureTonesStore
  , fileGetPureTones
  , fileGetPureTone
  , fileAddPureTone
  , fileModifyPureTone
  , fileRemovePureTone
  , filePureToneExists
  ) where

import Control.Monad.Except ( liftEither )
import Control.Monad.Trans.Except ( ExceptT(..), runExceptT )
import Text.Read ( readEither )
import Teintes.CoreV2.App ( Result, Error(..) )
import Teintes.CoreV2.Pure
import Teintes.CoreV2.Pure.Map
import Teintes.Persistence.FileIO
import Teintes.Persistence.Pure.Store

-- TODO - Update definition using PureTone data type

mkFilePureTonesStore :: FilePath -> PureTonesStore
mkFilePureTonesStore fp =
  PureTonesStore
    (fileGetPureTones   fp)
    (fileGetPureTone    fp)
    (fileAddPureTone    fp)
    (fileModifyPureTone fp)
    (fileRemovePureTone fp)
    (filePureToneExists fp)

fileGetPureTones :: FilePath -> GetPureTones
fileGetPureTones fp = runExceptT do
  psData <- ExceptT (fRead fp)
  liftEither (mapToError (readEither psData :: Either String PureTonesMap))

fileGetPureTone :: FilePath -> GetPureTone
fileGetPureTone fp id = runExceptT do
  ps <- ExceptT (fileGetPureTones fp)
  p  <- liftEither (lookupPureTone id ps)
  return (id, p)

fileAddPureTone :: FilePath -> AddPureTone
fileAddPureTone fp p@(PureTone name code man ser) = runExceptT do
  ps  <- ExceptT (fileGetPureTones fp)
  ps' <- pure (insertPureTone p ps)
  case ps' of
    Right ps'' -> ExceptT (writePureTones fp ps'')
    Left err -> liftEither (Left err)

fileModifyPureTone :: FilePath -> ModifyPureTone
fileModifyPureTone fp id m = runExceptT do
  ps  <- ExceptT (fileGetPureTones fp)
  ps' <- pure (updatePureTone id m ps)
  case ps' of
    Right ps'' -> ExceptT (writePureTones fp ps'')
    Left err -> liftEither (Left err)

fileRemovePureTone :: FilePath -> RemovePureTone
fileRemovePureTone fp id = runExceptT do
  ps  <- ExceptT (fileGetPureTones fp)
  ps' <- pure (deletePureTone id ps)
  case ps' of
    Right ps'' -> ExceptT (writePureTones fp ps'')
    Left err -> liftEither (Left err)

filePureToneExists :: FilePath -> PureToneExists
filePureToneExists fp id = do
  eps <- fileGetPureTones fp
  case eps of
    Left  e  -> return (Left e)
    Right ps ->
      case lookupPureTone id ps of
        Left  _ -> return (Right False)
        Right _ -> return (Right True)
      
writePureTones :: FilePath -> PureTonesMap -> IO (Result ())
writePureTones fp ps = do
  eRes <- fWrite fp (show ps)
  case eRes of
    Left  e -> return (Left e)
    Right _ -> return (Right ())

mapToError :: Either String PureTonesMap -> Either Error PureTonesMap
mapToError (Left  s) = Left (IOError s)
mapToError (Right x) = Right x
