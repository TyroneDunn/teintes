module ToneMap.Cli.Pigments.Interpreter where

import ToneMap.Cli.Runtime ( Runtime )
import ToneMap.Core.App ( Error(..), failure, success )
import ToneMap.Core.Pigments.Domain ( Pigment(..), PigmentsMap )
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
interpretPigmentsStoreInitialisationF runtime (InitialisePigmentsStore _schema next) = do
  return (next ())


interpretPigmentsStoreControlL :: Runtime -> PigmentsStoreControlL a -> IO a
interpretPigmentsStoreControlL runtime script
  = foldFree (interpretPigmentsStoreControlF runtime) script

interpretPigmentsStoreControlF :: Runtime -> PigmentsStoreControlF a -> IO a
interpretPigmentsStoreControlF runtime (LoadPigments next) = do
  let ps = empty
  return (next (success ps))

interpretPigmentsStoreControlF runtime (LoadPigment pid next) = do
  let p = Pigment "" "" "" ""
  return (next (success p))

interpretPigmentsStoreControlF runtime (StorePigment pid p next) = do
  return (next (success ()))

interpretPigmentsStoreControlF runtime (CheckPigmentExists pid next) = do
  return (next (success True))

{-
  = LoadPigments (Result PigmentsMap -> next)
  | LoadPigment ID (Result Pigment -> next)
  | StorePigment ID Pigment (Result () -> next)
  | CheckPigmentExists ID (Result Bool -> next)
-}
