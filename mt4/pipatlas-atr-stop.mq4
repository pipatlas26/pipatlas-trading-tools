//+------------------------------------------------------------------+
//|                                        PipAtlas - ATR Stop.mq4  |
//|            MIT License - original PipAtlas code, education only  |
//+------------------------------------------------------------------+
#property copyright "PipAtlas - MIT"
#property link      "https://pipatlas.com"
#property version   "1.01"
#property description "ATR trailing stop line + risk-based lot size hint. Educational - test on demo."
#property strict
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_color1  clrTeal
#property indicator_color2  clrGoldenrod
#property indicator_width1  2
#property indicator_width2  2

input int    AtrPeriod = 14;    // ATR period
input double Mult      = 2.5;   // ATR multiplier
input double RiskPct   = 1.0;   // Risk % per trade
input double Budget    = 1000;  // Account balance for the hint

// v1.01: a proper trailing stop. While price is above the line (teal) the stop
// only moves up; a close below it flips the line above price (gold), where it
// only moves down. Earlier versions started from the live price and drew a
// line that never matched the chart.

double StopLong[], StopShort[];
double gStop = 0;      // stop value of the last fully calculated bar
int    gDir  = 0;      // +1 long (stop below price), -1 short (stop above price)

int OnInit()
{
   SetIndexBuffer(0, StopLong);  SetIndexStyle(0, DRAW_LINE); SetIndexLabel(0, "ATR stop (long)");
   SetIndexBuffer(1, StopShort); SetIndexStyle(1, DRAW_LINE); SetIndexLabel(1, "ATR stop (short)");
   SetIndexEmptyValue(0, EMPTY_VALUE); SetIndexEmptyValue(1, EMPTY_VALUE);
   IndicatorShortName("PipAtlas ATR Stop(" + IntegerToString(AtrPeriod) + "," + DoubleToString(Mult, 1) + ")");
   gStop = 0; gDir = 0;
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason){ Comment(""); }

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   ArraySetAsSeries(StopLong, true); ArraySetAsSeries(StopShort, true); ArraySetAsSeries(close, true);
   if(rates_total < AtrPeriod + 3) return(0);

   int start;
   if(prev_calculated == 0)
   {
      start = rates_total - AtrPeriod - 2;
      for(int k = rates_total - 1; k > start; k--){ StopLong[k] = EMPTY_VALUE; StopShort[k] = EMPTY_VALUE; }
      gDir = (close[start] >= close[start + 1]) ? 1 : -1;
      double a0 = iATR(NULL, 0, AtrPeriod, start);
      gStop = (gDir > 0) ? close[start] - Mult * a0 : close[start] + Mult * a0;
      start--;
   }
   else
   {
      // recalculate from bar 1 (the last closed bar) using the stored state of bar 2
      start = MathMin(rates_total - prev_calculated + 1, rates_total - AtrPeriod - 3);
      if(start < 1) start = 1;
      // rebuild state from the buffers of the bar before `start`
      if(StopLong[start + 1] != EMPTY_VALUE){ gDir = 1;  gStop = StopLong[start + 1]; }
      else if(StopShort[start + 1] != EMPTY_VALUE){ gDir = -1; gStop = StopShort[start + 1]; }
   }

   for(int i = start; i >= 0; i--)
   {
      double a = iATR(NULL, 0, AtrPeriod, i);
      double dir = gDir, stop = gStop;
      if(a > 0)
      {
         if(dir > 0)
         {
            stop = MathMax(stop, close[i] - Mult * a);
            if(close[i] < stop){ dir = -1; stop = close[i] + Mult * a; }
         }
         else
         {
            stop = MathMin(stop, close[i] + Mult * a);
            if(close[i] > stop){ dir = 1; stop = close[i] - Mult * a; }
         }
      }
      StopLong[i]  = (dir > 0) ? stop : EMPTY_VALUE;
      StopShort[i] = (dir < 0) ? stop : EMPTY_VALUE;
      // keep the state of closed bars only, so the live bar can be recalculated each tick
      if(i >= 1){ gDir = (int)dir; gStop = stop; }
   }

   // risk hint for the current stop, using the broker's own tick value
   double cur = (StopLong[0] != EMPTY_VALUE) ? StopLong[0] : StopShort[0];
   double dist = MathAbs(close[0] - cur);
   double tickSize  = MarketInfo(Symbol(), MODE_TICKSIZE);
   double tickValue = MarketInfo(Symbol(), MODE_TICKVALUE);
   string hint = "n/a";
   if(dist > 0 && tickSize > 0 && tickValue > 0)
   {
      double riskCash = Budget * RiskPct / 100.0;
      double lots = riskCash / (dist / tickSize * tickValue);
      hint = "~" + DoubleToString(lots, 2) + " lots for " + DoubleToString(RiskPct, 1) + "% of " + DoubleToString(Budget, 0);
   }
   Comment("PipAtlas ATR Stop\n",
           (StopLong[0] != EMPTY_VALUE ? "Long" : "Short"), " stop: ", DoubleToString(cur, Digits),
           "  (", DoubleToString(dist, Digits), " away)\n",
           "Risk hint: ", hint,
           "\nEducation only - verify in the PipAtlas calculators.");
   return(rates_total);
}
//+------------------------------------------------------------------+
