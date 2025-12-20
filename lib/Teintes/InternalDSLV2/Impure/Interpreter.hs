module Teintes.InternalDSLV2.Impure.Interpreter
    ( runImpureToneL ) where

import Control.Monad.Free ( foldFree )
import Teintes.CoreV2.App ( Error(ResourceNotFound), ID, failure, success )
import Teintes.CoreV2.Impure ( ImpureTone(..), Component(..) )
import Teintes.CoreV2.Impure.Map ( ImpureTonesMap )
import Teintes.InternalDSLV2.Utils ( impureTonesDat )
import Teintes.InternalDSLV2.Impure.Language ( ImpureToneL, ImpureToneF(..) )
import Teintes.Persistence.Impure.FileStore -- TODO - explicit imports

import qualified Data.Map as Map ( toList )
import qualified Data.List.NonEmpty as NonEmpty ( map, toList )


runImpureToneL :: ImpureToneL a -> IO a
runImpureToneL = foldFree runImpureToneF

runImpureToneF :: ImpureToneF a -> IO a
runImpureToneF (AssertImpureToneExists iid next) = do
    res <- fileImpureToneExists impureTonesDat iid
    case res of
      Left error  -> return (next (Left error))
      Right False -> return (next (Left (ResourceNotFound ("Impure tone '" ++ iid ++ "' not found"))))
      Right True  -> return (next (Right ()))

runImpureToneF (PrintImpureTone i next) = do
    putStr (formatImpureTone i)
    return (next ())

runImpureToneF (PrintImpureTones is next) = do
    putStr (formatImpureTones is)
    return (next ())

runImpureToneF (ReadImpureTone iid next) = do
    eis <- fileGetImpureTone impureTonesDat iid
    case eis of
      Right i  -> return (next (success i))
      Left err -> return (next (failure err))

runImpureToneF (ReadImpureTones next) = do
    eis <- fileGetImpureTones impureTonesDat
    return (next eis)

runImpureToneF (RemoveImpureTone iid next) = do
    res <- fileRemoveImpureTone impureTonesDat iid
    return (next res)

runImpureToneF (StoreImpureTone i next) = do
    res <- fileAddImpureTone impureTonesDat i
    return (next res)

-- TODO - define app level take..., + handle symbol logic
runImpureToneF (TakeImpureTone iid next) = do
    eis <- fileTakeImpureTone impureTonesDat iid
    case eis of
      Right i  -> return (next (success i))
      Left err -> return (next (failure err))


formatImpureTones :: ImpureTonesMap -> String
formatImpureTones is =
    foldl (<>) "" $ map (\(i, cs) -> formatImpureTone (ImpureTone i cs)) $ Map.toList is

formatImpureTone :: ImpureTone -> String
formatImpureTone (ImpureTone iid cs) =
    "Impure Tone '" ++ iid ++ "'\n"
    ++ (foldl (<>) "" (NonEmpty.map formatComponent cs))

formatComponent :: Component -> String
formatComponent (Component p cid) =
    "  " ++ show p ++ ": " ++ " " ++ cid ++ "\n"



{-
λ IsDependee
  InsertComponent
  RemoveComponent
~ ImpureToneIsDependee
~ aPureToneIsDepenedee

runImpureToneF (AppendImpureToneUnit iid mu next) = do
  res <- fileAppendMixtureUnit impureTonesDat iid mu 
  return (next res)

runImpureToneF (MixturesDependOnMixture iid next) = do
  eis <- fileGetMixtures impureTonesDat
  case eis of
    Right is -> do
      let isDependedUpon = elem iid $ map (\(MUMixture id) -> id) $ filter isMixture $ map muType $ concat $ map snd $ Map.toList is
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isMixture (MUMixture _) = True
    isMixture _ = False

runImpureToneF (MixturesDependOnPigment pid next) = do
  eis <- fileGetMixtures impureTonesDat
  case eis of
    Right is -> do
      let isDependedUpon = elem pid $ map (\(MUPigment id) -> id) $ filter isPigment $ map muType $ concat $ map snd $ Map.toList is
      return (next (Success isDependedUpon))
    Left err -> return (next (Failure [err]))
  where
    isPigment (MUPigment _) = True
    isPigment _ = False
-}
