module ToneMap.Cli.Output.Worker where

import ToneMap.Core.App ( EventChan )
import ToneMap.Core.Output.Domain.CharGrid ( CharGrid, empty, diff )
import ToneMap.Core.Output.Domain.Pos ( Pos )
import ToneMap.Cli.Output.IO
  ( hClear
  , hGoto
--  , hPutCharGrid
--  , hPutPositionMap
  )
import Control.Concurrent ( ThreadId, forkIO, threadDelay )
import Control.Concurrent.Chan ( Chan, newChan, readChan, writeChan )
import Control.Concurrent.MVar ( MVar, newMVar, newEmptyMVar, tryReadMVar, tryTakeMVar, putMVar )
import Data.Map ( Map )
import qualified Data.Map as M
import System.IO ( Handle, hPutChar )

data OutputWorker
  = OutputWorker { owThreadId    :: ThreadId
                 , owRequestMVar :: MVar OutputWorkerRequest
                 , owRenderer    :: MVar CharWorkers }

-- TODO - Rename to DrawRequest
data OutputWorkerRequest
  = DisplayRequest CharGrid DisplayResponse

type DisplayResponse = MVar ()


newOutputWorker :: Handle -> EventChan -> IO OutputWorker 
newOutputWorker handle eventChan = do
  requestMVar <- newEmptyMVar
  cws <- newCharWorkers handle
  charWorkersMVar <- newMVar cws
  hClear handle
  threadId <- forkIO (runOutputWorker handle requestMVar charWorkersMVar eventChan empty) -- should it be, forever ?
  pure (OutputWorker threadId requestMVar charWorkersMVar)


runOutputWorker :: Handle -> MVar OutputWorkerRequest -> MVar CharWorkers -> EventChan -> CharGrid -> IO ()
runOutputWorker handle requestMVar charWorkers eventChan oldCharGrid = do
  mRequest <- tryTakeMVar requestMVar
  case mRequest of
    Nothing -> continue oldCharGrid
    Just (DisplayRequest charGrid responseMVar) -> do
--      hClear handle
--      hGoto handle (0,0)
--      hPutCharGrid handle charGrid
      --hPutPositionMap handle (diff oldCharGrid charGrid)
      let ps = diff oldCharGrid charGrid
      mCWs <- tryReadMVar charWorkers
      case mCWs of
        Nothing -> return ()
        Just cws -> sequence_ (map (requestPutChar cws) ps) -- TODO - replace with Brick genView/draw function
      putMVar responseMVar ()
      continue charGrid
  where
    continue charGrid' = do threadDelay 1667
                            runOutputWorker handle requestMVar charWorkers eventChan charGrid'


requestPutChar :: CharWorkers -> (Pos, Char) -> IO ()
requestPutChar charWorkers (p, c) = do
  case M.lookup p charWorkers of
    Just (CharWorker _ reqChan _) -> writeChan reqChan (PutCharRequest c)      
    Nothing -> return ()





newCharWorkers :: Handle -> IO CharWorkers
newCharWorkers hdl = do
  ws <- sequence (map (newCharWorker hdl) ps)
  return (M.fromList (map (\cw -> (cwPos cw, cw)) ws))
  where
    ps = [(x,y) | y <- [0..200], x <- [0..150]]


type CharWorkers = Map Pos CharWorker


data CharWorker
  = CharWorker { cwThreadId    :: ThreadId
               , cwRequestChan :: Chan CharWorkerRequest
               , cwPos         :: Pos }

data CharWorkerRequest
  = PutCharRequest Char 

newCharWorker :: Handle -> Pos -> IO CharWorker
newCharWorker hdl pos = do
  reqChan <- newChan
  tid <- forkIO (runCharWorker hdl pos reqChan)
  return (CharWorker tid reqChan pos)

runCharWorker :: Handle -> Pos -> Chan CharWorkerRequest -> IO ()
runCharWorker hdl pos reqChan = do
  (PutCharRequest c) <- readChan reqChan
  hGoto hdl pos
  hPutChar hdl c
  continue
  where
    continue = runCharWorker hdl pos reqChan
