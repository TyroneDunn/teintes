module Teintes.InternalDSLV2.QueryLanguage
    ( assertNotDependee
    , insertComponent
    , insertComponents
    , remove
    , removeComponent
    , storeImpureTone
    , storePureTone
    , view
    ) where

import Control.Monad.Free ( Free(..) )
import Data.List ( intercalate )
import Data.List.NonEmpty ( (<|) )
import Teintes.CoreV2.App ( Error(..), ID, Result )
import Teintes.CoreV2.Impure ( ImpureTone(..), Component(..), Components )
import Teintes.CoreV2.Impure.Map ( ImpureTonesMap )
import Teintes.CoreV2.Pure ( PureTone(..) )
import Teintes.CoreV2.Symbol.Domain ( Symbol(..), SymbolType(..) )
import Teintes.InternalDSLV2.SystemLanguage ( TeintesL )

import qualified Data.Map as Map
import qualified Data.List.NonEmpty as NonEmpty
import qualified Teintes.InternalDSLV2.SystemLanguage as TeintesL


insertComponent :: Component -> ID -> TeintesL ()
insertComponent c@(Component _ cid) iid = do
    r <- TeintesL.assertImpureToneExists iid
         >> TeintesL.assertSymbolExists cid
    case r of
      Left error -> TeintesL.logError error
      Right _ -> do
        ei <- TeintesL.takeImpureTone iid
        case ei of
          Left error' -> TeintesL.logError error'
          Right (ImpureTone _ cs) -> 
            TeintesL.removeSymbol iid
            >> storeImpureTone (ImpureTone iid (c <| cs))
            >> return ()

insertComponents :: Components -> ID -> TeintesL ()
insertComponents cs iid = do
    r <- TeintesL.assertImpureToneExists iid
         >> ( foldl1 (>>)
            . fmap (\(Component _ cid) -> TeintesL.assertSymbolExists cid) ) cs    
    case r of
      Left error -> TeintesL.logError error
      Right _ -> do
        ei <- TeintesL.takeImpureTone iid
        case ei of
          Left error' -> TeintesL.logError error'
          Right (ImpureTone _ cs') -> 
            TeintesL.removeSymbol iid
            >> storeImpureTone (ImpureTone iid (cs <> cs'))
            >> return ()


remove :: String -> TeintesL ()
remove x = do
    se <- TeintesL.lookupSymbol x
    case se of
      Left error -> TeintesL.logError error
      Right (Symbol _ symbolType) -> do
        a <- assertNotDependee x
        case a of
          Left error' -> TeintesL.logError error'
          Right _ -> case symbolType of
            ImpureToneType -> TeintesL.removeImpureTone x
                              >>  TeintesL.removeSymbol x
                              >>= handleError
            PureToneType   -> TeintesL.removePureTone x
                              >>  TeintesL.removeSymbol x
                              >>= handleError

removeComponent :: ID -> ID -> TeintesL ()
removeComponent cid iid = do
    ei <- TeintesL.assertImpureToneExists iid
          >> TeintesL.takeImpureTone iid
    case ei of
      Left error -> TeintesL.logError error
      Right (ImpureTone _ cs) -> do
        let cs' = NonEmpty.filter (\(Component _ cid') -> cid /= cid') cs
        if null cs'
        then TeintesL.storeImpureTone (ImpureTone iid cs)
             >> TeintesL.logError (InvalidInput "No remaining component(s)")
             -- TODO - ^ Use a more descriptive error type 
        else TeintesL.storeImpureTone (ImpureTone iid (NonEmpty.fromList cs'))
             >> return ()

storeImpureTone :: ImpureTone -> TeintesL ()
storeImpureTone i@(ImpureTone iid cs) = do
    let symbol = Symbol iid ImpureToneType
    sa <- TeintesL.symbolAvailable iid
          >> ( foldl1 (>>)
             . fmap (\(Component _ cid) -> TeintesL.assertSymbolExists cid) ) cs
    case sa of
      Left error -> TeintesL.logError error
      Right _    -> TeintesL.storeImpureTone i
                    >>  TeintesL.storeSymbol symbol
                    >>= handleError

storePureTone :: PureTone -> TeintesL ()
storePureTone p = do
    let name   = pureToneName p
    sa <- TeintesL.symbolAvailable name
    case sa of
      Left error -> TeintesL.logError error
      Right _    -> TeintesL.storePureTone p
                    >>  TeintesL.storeSymbol (Symbol name PureToneType)
                    >>= handleError

view :: ID -> TeintesL ()
view x = do
    se <- TeintesL.lookupSymbol x
    case se of
      Left error -> TeintesL.logError error
      Right (Symbol _ symbolType) -> case symbolType of
        ImpureToneType -> do
          etone <- TeintesL.readImpureTone x
          case etone of
            Left error' -> TeintesL.logError error'
            Right tone  -> TeintesL.printImpureTone tone
        PureToneType   -> do
          etone <- TeintesL.loadPureTone x
          case etone of
            Left error' -> TeintesL.logError error'
            Right tone  -> TeintesL.printPureTone tone

assertNotDependee :: String -> TeintesL (Result ())
assertNotDependee x = do
    se  <- TeintesL.lookupSymbol x
    eis <- TeintesL.readImpureTones
    case se of
      Left error -> return (Left error)
      Right (Symbol symbolName _) ->
        case eis of
        Left error' -> return (Left error')
        Right is ->
          if is `contains` symbolName
          then return (Left (DependencyError ("Symbol '" ++ x ++ "' is depended upon")))
          else return (Right ())
  where
    contains :: ImpureTonesMap -> String ->  Bool
    contains is x = if is == Map.empty
                    then False
                    else ( or 
                         . fmap (\(Component _ ci) ->  ci == x)
                         . foldl1 (<>)
                         . fmap (\(id,cs) -> cs)
                         . Map.toList ) is

handleError :: Result a -> TeintesL ()
handleError r = case r of
    Left e  -> TeintesL.logError e
    Right _ -> return ()
