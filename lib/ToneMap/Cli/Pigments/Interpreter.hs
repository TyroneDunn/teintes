module ToneMap.Cli.Pigments.Interpreter where

import ToneMap.Cli.Runtime ( Runtime )
import ToneMap.Core.App ( success )
import ToneMap.Core.Pigments.Domain ( Pigment(..) )
import ToneMap.Core.Pigments.Language.Effect
  ( PigmentsStoreControlL
  , PigmentsStoreControlF(..)
  , PigmentsStoreInitialisationL
  , PigmentsStoreInitialisationF(..) )
import Control.Monad.Free ( foldFree )
import Data.Map ( empty )

interpretPigmentsStoreInitialisationL :: Runtime -> PigmentsStoreInitialisationL a -> IO a
interpretPigmentsStoreInitialisationL runtime script
  = foldFree (interpretPigmentsStoreInitialisationF runtime) script

interpretPigmentsStoreInitialisationF :: Runtime -> PigmentsStoreInitialisationF a -> IO a
interpretPigmentsStoreInitialisationF _runtime (InitialisePigmentsStore _schema next) = do
  return (next ())


interpretPigmentsStoreControlL :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlL runtime script
  = foldFree (interpretPigmentsStoreControlF runtime) script

interpretPigmentsStoreControlF :: Runtime -> PigmentsStoreControlF a -> IO a
interpretPigmentsStoreControlF _runtime (LoadPigments next) = do
  return (next (success empty))

interpretPigmentsStoreControlF _runtime (LoadPigment _pid next) = do
  return (next (success (Pigment "" "" "" "")))

interpretPigmentsStoreControlF _runtime (StorePigment _pid _p next) = do
  return (next (success ()))

interpretPigmentsStoreControlF _runtime (CheckPigmentExists _pid next) = do
  return (next (success True))
