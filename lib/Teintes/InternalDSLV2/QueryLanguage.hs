module Teintes.InternalDSLV2.QueryLanguage
    ( assertNotDependee
    , insertComponent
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
import Teintes.CoreV2.Impure ( ImpureTone(..), Component(..) )
import Teintes.CoreV2.Impure.Map ( ImpureTonesMap )
import Teintes.CoreV2.Pure ( PureTone(..) )
import Teintes.InternalDSLV2.SystemLanguage ( TeintesL )
import Teintes.InternalDSLV2.Symbol.Domain ( Symbol(..), SymbolType(..) )

import qualified Data.Map as Map
import qualified Data.List.NonEmpty as NonEmpty
import qualified Teintes.InternalDSLV2.SystemLanguage as TeintesL


{- TODO - Define simplify impure tone command
        - Define collect common components command

  ~ simplify impure tone components
  ~   get all proportion gcd
  ~   div all proportions by gcd

simplify should be a seperate command...
if actively mixing a tone, there is some context for proportions
-}


insertComponent :: Component -> ID -> TeintesL ()
insertComponent c@(Component _ cid) iid = do
    r <- TeintesL.assertImpureToneExists iid >> TeintesL.assertSymbolExists cid
    case r of
      Left error -> TeintesL.logError error
      Right _ -> do
        ei <- TeintesL.takeImpureTone iid
        case ei of
          Left error' -> TeintesL.logError error'
          Right (ImpureTone _ cs) -> do
            TeintesL.removeSymbol iid >> storeImpureTone (ImpureTone iid (c <| cs))
            return ()

removeComponent :: ID -> ID -> TeintesL ()
removeComponent cid iid = do
    ei <- TeintesL.assertImpureToneExists iid >> TeintesL.takeImpureTone iid
    case ei of
      Left error -> TeintesL.logError error
      Right (ImpureTone _ cs) -> do
        let cs' = NonEmpty.filter (\(Component _ cid') -> cid /= cid') cs
        if null cs'
        then TeintesL.storeImpureTone (ImpureTone iid cs) >>
             TeintesL.logError (InvalidInput "No remaining component(s)")  -- TODO - Provide more descriptive error type 
        else TeintesL.storeImpureTone (ImpureTone iid (NonEmpty.fromList cs')) >>
             return ()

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
            ImpureToneType -> TeintesL.removeImpureTone x >>
                              TeintesL.removeSymbol x     >>=
                              handleError
            PureToneType   -> TeintesL.removePureTone x >>
                              TeintesL.removeSymbol x   >>=
                              handleError

storeImpureTone :: ImpureTone -> TeintesL ()
storeImpureTone i@(ImpureTone iid cs) = do
    let symbol = Symbol iid ImpureToneType
    sa <- TeintesL.symbolAvailable iid >>
          (foldl1 (>>) . NonEmpty.map (\(Component _ cid) -> TeintesL.assertSymbolExists cid)) cs
    case sa of
      Left error -> TeintesL.logError error
      Right _    -> TeintesL.storeImpureTone i  >>
                    TeintesL.storeSymbol symbol >>=
                    handleError

storePureTone :: PureTone -> TeintesL ()
storePureTone p = do
    let name   = pureToneName p
        symbol = Symbol name PureToneType
    sa <- TeintesL.symbolAvailable name
    case sa of
      Left error -> TeintesL.logError error
      Right _    -> TeintesL.storePureTone p    >>
                    TeintesL.storeSymbol symbol >>=
                    handleError

view :: ID -> TeintesL ()
view x = do
    se <- TeintesL.lookupSymbol ( x)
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
    se <- TeintesL.lookupSymbol x
    case se of
      Left error -> return (Left error)
      Right (Symbol symbolName _) -> do
        eis <- TeintesL.readImpureTones
        case eis of
          Left error' -> return (Left error')
          Right is ->
            if (contains symbolName is)
            then return (Left (DependencyError ("Symbol '" ++ x ++ "' is depended upon")))
            else return (Right ())
  where
    contains :: String -> ImpureTonesMap ->  Bool
    contains x is | null (Map.toList is) = False
                  | otherwise =
                        or
                        $ NonEmpty.map (== x)
                        $ NonEmpty.map (\(Component _ ci) ->  ci)
                        $ foldl1 (<>)
                        $ map (\(id,cs) -> cs)
                        $ Map.toList is

handleError :: Result a -> TeintesL ()
handleError r = case r of
    Left e  -> TeintesL.logError e
    Right _ -> return ()
