module ToneMap.Interpreter.Interpreter where

import ToneMap.Core.App.Domain.Render ( RenderRequestData(RenderError) )
import ToneMap.Core.App.Language.Event ( requestRender )
import ToneMap.Core.App.Language.Effect ( Effect(..), AppEffect(..) )
import ToneMap.Interpreter.Runtime ( Runtime(..) )
import ToneMap.Interpreter.Pigments.Interpreter ( interpretPigmentsStoreEffect )
import Control.Monad.Free ( foldFree )
import Control.Concurrent.Chan ( writeChan )

interpretScript :: Runtime -> Effect a -> IO a
interpretScript runtime (Effect script) =
  foldFree (interpretAppEffect runtime) script

interpretAppEffect :: Runtime -> AppEffect a -> IO a

interpretAppEffect
  (Runtime eventChan _)
  (ThrowError err next) = do
    writeChan eventChan (requestRender (RenderError err))
    pure (next ())

interpretAppEffect
  (Runtime eventChan _)
  (Render rd next) = do
    writeChan eventChan (requestRender rd)
    pure (next ())

interpretAppEffect runtime
  (EvalPigmentsStoreEffect effect next) = do
    result <- interpretPigmentsStoreEffect runtime effect
    pure (next result)

-- ...
