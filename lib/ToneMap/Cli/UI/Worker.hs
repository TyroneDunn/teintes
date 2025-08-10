module ToneMap.Cli.UI.Worker ( forkUiWorker ) where

import ToneMap.Core.App ( EventChan, EventL, Model, initialModel, writeChan, keyPressed, requestTerminateApp )
import ToneMap.Core.Output.Domain.Pos ( Pos )
import Control.Concurrent ( ThreadId, forkIO, threadDelay )
import Control.Concurrent.Chan ( Chan, newChan, readChan, writeChan )
import Control.Concurrent.MVar ( MVar, newMVar, newEmptyMVar, tryReadMVar, tryTakeMVar, putMVar )
import Data.Map ( Map )
import qualified Data.Map as M

import Brick
  ( App(..), AttrMap, BrickEvent(..), EventM, Widget
  , defaultMain, neverShowCursor
  , attrMap, AttrName, emptyWidget, str, vBox
  , halt )
import Brick.BChan ( newBChan, writeBChan )
import Brick.Widgets.Border
import Brick.Widgets.Border.Style
import Brick.Widgets.Center
import Graphics.Vty ( defaultConfig, defAttr, Event(..), Key(..), Modifier(MCtrl) )

import Data.Sequence ( Seq )
import qualified Data.Sequence as S
import Linear.V2 ( V2(..) )
import Lens.Micro ( (^.) )
import Control.Monad ( void )
import Control.Monad.IO.Class ( liftIO )


forkUiWorker :: EventChan -> IO Model
forkUiWorker eventChan = defaultMain (initialApp eventChan) initialModel


initialApp :: EventChan -> App Model () ()
initialApp eventChan 
  = App { appDraw         = draw
        , appChooseCursor = neverShowCursor
        , appHandleEvent  = handleEvent eventChan
        , appStartEvent   = pure ()
        , appAttrMap      = const (attrMap defAttr []) }

-- TODO - Define draw function
draw :: Model -> [Widget n]
draw _model
  = [ vBox [ str "Hello?"
           , str "Can you hear me now?" ]
    ]

-- TODO - Map user inputs to app events (in case of interactive mode)
--          Reference Core/Input/Language/Parser module
--          Consider, should I dispatch eventOccurred or actual key mapping...
--      - Implement graceful Halt/TerminateApp
--          Close resources before halt
--          This can be done using custom app event: terminateUiWorker
--          Should this be an OutputApiL Event?
handleEvent :: EventChan -> BrickEvent () () -> EventM () Model ()
handleEvent eventChan
  (VtyEvent (EvKey (KChar c) []))
    | c `elem` "qQ" = terminateUiWorker eventChan

handleEvent eventChan
  (VtyEvent (EvKey (KChar c) [MCtrl]))
    | c `elem` "cC" = terminateUiWorker eventChan

handleEvent _ _ = pure ()

terminateUiWorker :: EventChan -> EventM () Model ()
terminateUiWorker eventChan = do
        liftIO (putStrLn "Quitting...")
        eventChan <+ requestTerminateApp
        halt

(<+) :: EventChan -> EventL () -> EventM () Model ()
chan <+ event = liftIO (writeChan chan event)
