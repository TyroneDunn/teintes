module ToneMap.Core.App.Infrustructure.Update where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Infrustructure.EventChan ( EventChan, readChan, writeChan )
import ToneMap.Core.App.Language ( parseEventL, EffectL, requestPutView )
import ToneMap.Core.Output.Domain ( View(..) )
import Control.Monad.Free ( Free( Pure ) )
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
      requestRenderView c v = writeChan c (requestPutView v)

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
