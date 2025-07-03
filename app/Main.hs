module Main where

{- Top-Level Main Interactive Loop

TODO - Define InitEvent that configures default stores, input source,
       output sink
TODO - Move update loop to library module
TODO - Initialising a store should be an app level event
TODO - Define request display view event
       TuiDisplayRequest
         creates subsequent displayTuiView effect
TODO - Define display view effect
TODO - Define view generator, genView :: Model -> UI
       genView function can return many different UI results, such as:
         * TUI character grid
         * Virtual DOM
         * HTML
         * Native UI
         * etc ...
TODO - Declare an additional output/display worker. The role of
       output worker is to take UI structure and to display it
       in appropriate medium (eg tui, gui, server call, &.)
       TuiWorker
         * Interprets displayTuiEffects into IO actions
         * Handles state diff logic
-}

import ToneMap.Interpreter.Runtime
import ToneMap.Interpreter.Control
import ToneMap.Core.App.Domain (Model)
import ToneMap.Core.App.Language.Event
import Control.Concurrent.Chan
import ToneMap.Core.App.Language.Parser ( parse )

initEvent :: Event
initEvent = undefined

initModel :: Model
initModel = undefined

main :: IO ()
main = do
  runtime <- newRuntime
  interpreter <- startInterpreter runtime
  let eventChan = rtEventChan runtime
  writeChan eventChan initEvent
  updateLoop runtime interpreter Nothing initModel
  stopInterpreter interpreter runtime

updateLoop
  :: Runtime
  -> Interpreter
  -> Model
  -> IO ()
updateLoop runtime interpreter model = do
  let eventChan = rtEventChan runtime
--  writeChan eventChan (requestRender model)
  event <- readChan eventChan
  case event of
    quit -> return ()
    _    -> do let (newModel, effects) = parse model event
--                 tuiView = genTuiView newModel :: TuiView
--             writeChan eventChan (requestPutView tuiView)  
               interpret interpreter runtime effects
--             threadDelay 1000000
               updateLoop runtime interpreter model

{- TODO
Define genTuiView :: Model -> TuiView
       requestPutView :: TuiView -> Event
-}
