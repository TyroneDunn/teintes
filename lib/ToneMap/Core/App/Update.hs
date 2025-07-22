module ToneMap.Core.App.Update where

import ToneMap.Core.App.Domain ( Model, RenderRequestData(..) )
import ToneMap.Core.App.EventChan ( EventChan, readChan, writeChan )
import ToneMap.Core.App.Language ( parseEventL, EffectL )
import ToneMap.Core.App.Language.Event.Scripts ( requestRender )
import ToneMap.Core.Output.Domain ( View(..) )
import Control.Concurrent ( threadDelay )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )

updateLoop :: (EffectL () -> IO ()) -> Model -> EventChan -> IO ()
updateLoop interpret model eventChan = do
  event <- readChan eventChan
  let (model', effects) = execState (parseEventL event) (model, Pure ())
      tuiView = genTuiView model'
  interpret effects
  writeChan eventChan (requestRender (RenderView tuiView))
  -- threadDelay 1000
  updateLoop interpret model' eventChan


{-
TODO - Define view generator, genView :: Model -> UI
     - Rename to genBuffer
-}
genTuiView :: Model -> View
genTuiView _model = CliView
 ["                                                                                                                                                 "
 ,"                                                           Hello there                                                                           "
 ,"                                                             wake up.                                                                            "
 ,"                                                                                                                                                 "
 ,"                                                         We need to find                                                                         "
 ,"                                                         Cirse and Diana.                                                                        "
 ,"                                                                                                                                                 "
 
 ]
