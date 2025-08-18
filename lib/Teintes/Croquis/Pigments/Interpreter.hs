module Teintes.Croquis.Pigments.Interpreter where

import Teintes.Core.App.Domain ( success )
import Teintes.Core.Pigments.Domain ( Pigment(..) )
import Teintes.Core.Pigments.Language
  ( PigmentsStoreControlL
  , PigmentsStoreControlF(..) )
import Control.Monad.Free ( foldFree )
import Data.Map ( empty )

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
