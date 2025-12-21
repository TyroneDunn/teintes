module Teintes.ExternalDSL.Parser where

import Control.Applicative
import Data.Char

newtype Parser a = P (String -> [(a,String)])

parse :: Parser a -> String -> [(a,String)]
parse (P p) input = p input

instance Functor Parser where
  -- fmap : :(a -> b) -> Parser a -> Parser b
  fmap g p = P (\input -> case parse p input of
                            []            -> []
                            [(v, output)] -> [(g v, output)])

instance Applicative Parser where
  -- pure :: a -> Parser a
  pure x    = P (\input -> [(x, input)])
  -- (<*>) :: Parser (a -> b) -> Parser a -> Parser b
  pg <*> px = P (\input -> case parse pg input of
                             []           -> []
                             [(g,output)] -> parse (g <$> px) output)

instance Alternative Parser where
  -- empty :: Parser a
  empty   = P (\input -> [])
  -- (<|>) :: Parser a -> Parser a -> Parser a
  p <|> q = P (\input -> case parse p input of
                           []           -> parse q input
                           [(v,output)] -> [(v,output)])

instance Monad Parser where
  -- (>>=) :: Parser a -> (a -> Parser b) -> Parser b
  px >>= f = P (\input -> case parse px input of
                            []           -> []
                            [(x,output)] -> parse (f x) output)



-- Parsing Primitives

-- item - fails if the input string is empty, otherwise succeeds with the first
-- character as the result value.
-- The item parser is the basic building block from which all other parsers
-- that consume characters from the input will ultimately be constructed.
item :: Parser Char
item = P (\input -> case input of
                      [] -> []
                      (x:xs) -> [(x,xs)])

satisfies :: (Char -> Bool) -> Parser Char
satisfies p = do x <- item
                 if p x then return x else empty

digit :: Parser Char
digit  = satisfies isDigit

lower :: Parser Char
lower  = satisfies isLower

upper :: Parser Char
upper  = satisfies isUpper

letter :: Parser Char
letter  = satisfies isAlpha

alphanum :: Parser Char
alphanum  = satisfies isAlphaNum

char :: Char -> Parser Char
char x = satisfies (== x)

string :: String -> Parser String
string []     = return []
string (x:xs) = do char x
                   string xs
                   return (x:xs)

space :: Parser ()
space = do many (satisfies (\c -> generalCategory c == Space))
           return ()

somespace :: Parser ()
somespace = do some (satisfies (\c -> generalCategory c == Space))
               return ()

-- Control chars are for testing, remove in production
lineSeparator :: Parser ()
lineSeparator = do space
                   some (satisfies (\c -> generalCategory c == LineSeparator
                                          || c == '\n'
                                          || c == '\r'
                                          || c == '\x2028'
                                          || c == '\x2029'
                                          || c == '\x85' ))
                   space
                   return ()

identifier' :: Parser String
identifier' = do x  <- lower
                 xs <- many alphanum
                 return (x:xs)

natural' :: Parser Int
natural' = do xs <- some digit
              return (read xs)

integer' :: Parser Int
integer' = do char '-'
              n <- natural
              return (-n)
           <|> natural

token :: Parser a -> Parser a
token p = do space
             v <- p
             space
             return v

identifier :: Parser String
identifier = token identifier'

natural :: Parser Int
natural = token natural'

integer :: Parser Int
integer = token integer'

symbol :: String -> Parser String
symbol xs = token (string xs)

keyword :: String -> Parser String
keyword xs = do space
                s <- string xs
                (somespace <|> lineSeparator)
                space
                return s
