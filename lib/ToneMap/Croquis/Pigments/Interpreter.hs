module ToneMap.Croquis.Pigments.Interpreter where

import ToneMap.Core.App.Domain ( success )
import ToneMap.Core.Pigments.Domain ( Pigment(..) )
import ToneMap.Core.Pigments.Language
  ( PigmentsStoreInitialisationL
  , PigmentsStoreInitialisationF(..)
  , PigmentsStoreControlL
  , PigmentsStoreControlF(..) )
import Control.Monad.Free ( foldFree )
import Data.Map ( empty )

interpretPigmentsStoreInitialisationL :: PigmentsStoreInitialisationL a -> IO a
interpretPigmentsStoreInitialisationL = foldFree interpretPigmentsStoreInitialisationF

interpretPigmentsStoreInitialisationF :: PigmentsStoreInitialisationF a -> IO a
interpretPigmentsStoreInitialisationF (InitialisePigmentsStore _schema next) = do
  putStrLn "[DEBUG] - Effect - Pigments Store Initialisation - Initialise Pigments Store"
  pure (next ())


interpretPigmentsStoreControlL :: PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlL = foldFree interpretPigmentsStoreControlF

interpretPigmentsStoreControlF :: PigmentsStoreControlF a -> IO a
interpretPigmentsStoreControlF (LoadPigments next) = do
  putStrLn "[DEBUG] - Effect - Pigments Store Control - Load Pigments"
  pure (next (success empty))

interpretPigmentsStoreControlF (LoadPigment _pid next) = do
  putStrLn "[DEBUG] - Effect - Pigments Store Control - Load Pigment"
  let pigment = Pigment " "  " "  " "  " "
  pure (next (success pigment))

interpretPigmentsStoreControlF (StorePigment _pid _pigment next) = do
  putStrLn "[DEBUG] - Effect - Pigments Store Control - Store Pigment"
  pure (next (success ()))

interpretPigmentsStoreControlF (CheckPigmentExists _pid next) = do
  putStrLn "[DEBUG] - Effect - Pigments Store Control - Check Pigment Exists"
  pure (next (success True))
