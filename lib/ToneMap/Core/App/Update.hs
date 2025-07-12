module ToneMap.Core.App.Update where

import ToneMap.Core.App.Domain ( Model, RenderRequestData(..) )
import ToneMap.Core.App.EventChan ( EventChan )
import ToneMap.Core.App.Language ( EventL, parseEventL, EffectL )
import ToneMap.Core.App.Language.Event.Scripts ( requestRender )
import Control.Concurrent ( threadDelay )
import Control.Concurrent.Chan ( Chan, readChan, writeChan )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )

{-
TODO - Define view generator, genView :: Model -> UI
       genView function can return many different UI results, such as:
         * TUI character grid
         * Virtual DOM
         * HTML
         * Native UI
         * etc ...
-}

updateLoop :: (EffectL () -> IO ()) -> Model -> EventChan -> IO ()
updateLoop interpret model eventChan = do
  writeChan eventChan (requestRender (RenderModel model))
  event <- readChan eventChan
  let (model', effects) = execState (parseEventL event) (model, Pure ())
--tuiView = genTuiView newModel :: TuiView
--writeChan eventChan (requestPutView tuiView)  
  interpret effects
  threadDelay 1000000
  updateLoop interpret model' eventChan
