module ToneMap.Core.App.Update where

import ToneMap.Core.App.Domain ( Model, RenderRequestData(..) )
import ToneMap.Core.App.EventChan ( EventChan, readChan, writeChan )
import ToneMap.Core.App.Language ( EventL, parseEventL, EffectL )
import ToneMap.Core.App.Language.Event.Scripts ( requestRender )
import ToneMap.Core.Output.Domain ( View(..) )
import Control.Concurrent ( threadDelay )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )

runUpdate :: (EffectL () -> IO ()) -> Model -> EventChan -> IO ()
runUpdate interpret model eventChan = do
  event <- readChan eventChan
  let (model', effects') = parse model event
      view' = mkView model'
  interpret effects'
  requestRenderView eventChan view'
  runUpdate interpret model' eventChan
    where
      parse m e = execState (parseEventL e) (m, Pure ())
      requestRenderView c v = writeChan c (requestRender (RenderView v))


mkView :: Model -> View
mkView _model = CliView
 ["                                                                                                                                                 "
 ,"                                                           Hello there                                                                           "
 ,"                                                             wake up.                                                                            "
 ,"                                                                                                                                                 "
 ,"                                                         We need to find                                                                         "
 ,"                                                         Cirse and Diana.                                                                        "
 ,"                                                                                                                                                 "
 
 ]
