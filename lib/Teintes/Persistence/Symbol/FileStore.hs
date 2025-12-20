{-# LANGUAGE BlockArguments #-}
module Teintes.Persistence.Symbol.FileStore
    ( mkFileSymbolsStore
    , fileLookupSymbol
    , fileStoreSymbol
    , fileRemoveSymbol
    , fileSymbolExists
    ) where

import Control.Monad.Except ( liftEither )
import Control.Monad.Trans.Except ( ExceptT(..), runExceptT )
import Text.Read ( readEither )
import Teintes.CoreV2.App ( Result, Error(..) )
import Teintes.InternalDSLV2.Symbol.Domain  -- TODO - Explicit imports
import Teintes.InternalDSLV2.Symbol.Store  -- TODO - Explicit imports
import Teintes.Persistence.FileIO
import Teintes.Persistence.Symbol.Map


mkFileSymbolsStore :: FilePath -> SymbolsStore
mkFileSymbolsStore fp =
    SymbolsStore
      (fileLookupSymbol fp)
      (fileRemoveSymbol fp)
      (fileStoreSymbol  fp)
      (fileSymbolExists fp)

fileLookupSymbols :: FilePath -> IO (Result SymbolsMap)
fileLookupSymbols fp = runExceptT do
    ssData <- ExceptT (fRead fp)
    liftEither (mapToError (readEither ssData :: Either String SymbolsMap))

fileLookupSymbol :: FilePath -> LookupSymbol
fileLookupSymbol fp name = runExceptT do
    ss <- ExceptT (fileLookupSymbols fp)
    s  <- liftEither (lookupSymbol name ss)
    return s

fileRemoveSymbol :: FilePath -> RemoveSymbol
fileRemoveSymbol fp name = runExceptT do
    ss  <- ExceptT (fileLookupSymbols fp)
    ss' <- pure (deleteSymbol name ss)
    case ss' of
      Right ss'' -> ExceptT (writeSymbols fp ss'')
      Left err -> liftEither (Left err)

fileStoreSymbol :: FilePath -> StoreSymbol
fileStoreSymbol fp s = runExceptT do
    ss  <- ExceptT (fileLookupSymbols fp)
    ss' <- pure (insertSymbol s ss)  -- TODO - replace with let binding
    case ss' of
      Right ss'' -> ExceptT (writeSymbols fp ss'')
      Left err -> liftEither (Left err)

fileSymbolExists :: FilePath -> SymbolExists
fileSymbolExists fp name = do
    ess <- fileLookupSymbols fp
    case ess of
      Left  e  -> return (Left e)
      Right ss -> case lookupSymbol name ss of
        Left  _ -> return (Right False)
        Right _ -> return (Right True)
      
writeSymbols :: FilePath -> SymbolsMap -> IO (Result ())
writeSymbols fp ss = do
    eRes <- fWrite fp (show ss)
    case eRes of
      Left  e -> return (Left e)
      Right _ -> return (Right ())

mapToError :: Either String SymbolsMap -> Either Error SymbolsMap
mapToError (Left  s) = Left (IOError s)
mapToError (Right x) = Right x
