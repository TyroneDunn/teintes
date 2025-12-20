{-# LANGUAGE BlockArguments #-}
module Teintes.Persistence.Impure.FileStore
  ( mkFileImpureTonesStore
  , fileAddImpureTone
  , fileGetImpureTone
  , fileGetImpureTones
  , fileImpureToneExists
  , fileModifyImpureTone
  , fileRemoveImpureTone
  , fileTakeImpureTone
--  , fileAppendImpureToneUnit
  ) where

import Teintes.CoreV2.App
import Teintes.CoreV2.Impure
import Teintes.CoreV2.Impure.Map
import Teintes.InternalDSLV2.Impure.Store
import Teintes.Persistence.FileIO ( fRead, fWrite )
import Control.Monad.Trans.Except ( ExceptT(..), runExceptT )
import Control.Monad.Except
import Text.Read ( readEither )
import Data.Map ( adjust )

-- TODO - Refactor and simplify logic

fileAddImpureTone :: FilePath -> AddImpureTone
fileAddImpureTone fp i = runExceptT do
  ms  <- ExceptT (fileGetImpureTones fp)
  ms' <- liftEither (insertImpureTone i ms)
  ExceptT (writeImpureTones fp ms')

fileGetImpureTone :: FilePath -> GetImpureTone
fileGetImpureTone fp iid = runExceptT do
  ms <- ExceptT (fileGetImpureTones fp)
  i  <- liftEither (lookupImpureTone iid ms)
  return i

fileGetImpureTones :: FilePath -> GetImpureTones
fileGetImpureTones fp = runExceptT do
  msData <- ExceptT (fRead fp)
  let eMs = readEither msData :: Either String ImpureTonesMap
  case eMs of
    Left e   -> throwError (IOError "Failed to parse impure tones data.")
    Right ms -> return ms

fileImpureToneExists :: FilePath -> ImpureToneExists
fileImpureToneExists fp iid = runExceptT do
  ms  <- ExceptT (fileGetImpureTones fp)
  case lookupImpureTone iid ms of
    Left  _ -> return False
    Right _ -> return True

fileModifyImpureTone :: FilePath -> ModifyImpureTone
fileModifyImpureTone fp iid (ImpureTone _ cs) = runExceptT do
  ms  <- ExceptT (fileGetImpureTones fp)
  ms' <- liftEither (updateImpureTone iid cs ms)
  ExceptT (writeImpureTones fp ms')

fileRemoveImpureTone :: FilePath -> RemoveImpureTone
fileRemoveImpureTone fp iid = runExceptT do
  ms  <- ExceptT (fileGetImpureTones fp)
  ms' <- liftEither (deleteImpureTone iid ms)
  ExceptT (writeImpureTones fp ms')

fileTakeImpureTone :: FilePath -> TakeImpureTone
fileTakeImpureTone fp iid = runExceptT do
  is  <- ExceptT (fileGetImpureTones fp)
  i   <- liftEither (lookupImpureTone iid is)
  is' <- liftEither (deleteImpureTone iid is)
  ExceptT (writeImpureTones fp is')
  return i

{-
fileTakeImpureTone :: FilePath -> TakeImpureTone
fileTakeImpureTone fp iid = runExceptT do
  ms <- ExceptT (fileGetImpureTones fp)
  ei  <- liftEither (lookupImpureTone iid ms)
  case ei of
    Left error -> return (Left error)
    Right i -> do
      ei' <- liftEither (deleteImpureTone iid ms)
      case ei' of
        Left error' -> return (Left error)
        Right is' -> do writeImpureTones fp is'
                        return (Right i)
-}
      

{-
fileAppendImpureToneUnit :: FilePath -> AppendImpureToneUnit
fileAppendImpureToneUnit fp mid mu = runExceptT do
  ms  <- ExceptT (fileGetImpureTones fp)
  let ms' = adjust (simplify . (mu:)) mid ms
  ExceptT (writeImpureTones fp ms')
-}

writeImpureTones :: FilePath -> ImpureTonesMap -> IO (Result ())
writeImpureTones fp ms = fWrite fp (show ms)

mkFileImpureTonesStore :: FilePath -> ImpureTonesStore
mkFileImpureTonesStore fp =
   ImpureTonesStore
     (fileAddImpureTone fp)
     (fileGetImpureTone fp)
     (fileGetImpureTones fp)
     (fileImpureToneExists fp)
     (fileModifyImpureTone fp)
     (fileRemoveImpureTone fp)
     (fileTakeImpureTone fp)
  -- (fileAppendImpureToneUnit fp)
