module ToneMap.Interpreter.Interpreter where

import ToneMap.Core.App.Language.Effect ( Effect(..), AppEffect(..) )
import ToneMap.Interpreter.Runtime ( Runtime )
import ToneMap.Interpreter.Pigments.Interpreter ( interpretPigmentsStoreEffect )
import Control.Monad.Free ( foldFree )

interpretScript :: Runtime -> Effect a -> IO a
interpretScript runtime (Effect script) =
  foldFree (interpretAppEffect runtime) script

interpretAppEffect :: Runtime -> AppEffect a -> IO a

interpretAppEffect runtime
  (ThrowError error next) = do
    -- TODO - add display error to event queue 
    pure (next ())

interpretAppEffect runtime
  (EvalPigmentsStoreEffect effect next) = do
    result <- interpretPigmentsStoreEffect runtime effect
    pure (next result)
