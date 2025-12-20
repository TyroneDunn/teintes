module Teintes.InternalDSLV2.Pure.Interpreter
    ( runPureToneL ) where

import Control.Monad.Free ( foldFree )
import Teintes.CoreV2.App ( failure, success )
import Teintes.CoreV2.Pure ( PureTone(..) )
import Teintes.InternalDSLV2.Pure.Language ( PureToneL, PureToneF(..) )
import Teintes.InternalDSLV2.Utils ( pureTonesDat )
import Teintes.Persistence.Pure.FileStore

-- TODO - Depend upon abstract store interface


runPureToneL :: PureToneL a -> IO a
runPureToneL = foldFree runPureToneF

runPureToneF :: PureToneF a -> IO a
runPureToneF (LoadPureTone pid next) = do
    ep <- fileGetPureTone pureTonesDat pid
    case ep of
      Right p -> return (next (success (snd p)))
      Left err -> return (next (failure err))

runPureToneF (LoadPureTones next) = do
    eps <- fileGetPureTones pureTonesDat
    return (next eps)
  
runPureToneF (ModifyPureTone pid p next) = do
    res <- fileModifyPureTone pureTonesDat pid p
    return (next res)

runPureToneF (PureToneExists pid next) = do
    res <- filePureToneExists pureTonesDat pid
    case res of
      Right e -> return (next (success e))
      Left err -> return (next (failure err))

runPureToneF (RemovePureTone pid next) = do
    res <- fileRemovePureTone pureTonesDat pid
    return (next res)

runPureToneF (StorePureTone p next) = do
    res <- fileAddPureTone pureTonesDat p
    return (next res)

runPureToneF (PrintPureTone p next) = do
    putStrLn (formatPureTone p)
    return (next ())

runPureToneF (PrintPureTones ps next) = do
    mapM_ (putStrLn . formatPureTone) ps
    return (next ())

formatPureTone :: PureTone -> String
formatPureTone (PureTone name code man ser) =
       "Pure Tone\n"
    ++ "  Name: "         ++ name ++ "\n"
    ++ "  Code: "         ++ code ++ "\n"
    ++ "  Manufacturer: " ++ man  ++ "\n"
    ++ "  Series: "       ++ ser
