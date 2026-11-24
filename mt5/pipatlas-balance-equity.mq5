//+------------------------------------------------------------------+
//|                                    PipAtlas Balance & Equity.mq5 |
//|                         https://pipatlas.com/tools                |
//|  Plots account balance and equity forward from the moment you     |
//|  attach it (updated every tick on the current bar), with          |
//|  drawdown-from-peak and margin-level alerts. It records what      |
//|  happens from now on - it cannot rebuild the curve for time       |
//|  before it was attached.                                          |
//|  Education only, never financial advice.                          |
//+------------------------------------------------------------------+
#property copyright "PipAtlas - https://pipatlas.com"
#property link      "https://pipatlas.com/tools"
#property version   "1.01"
#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrSteelBlue
#property indicator_width1  2
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrangeRed
#property indicator_width2  2
#property indicator_label1  "Balance"
#property indicator_label2  "Equity"

input double InpMarginLevelAlert = 150.0; // Margin level alert below (%)
input double InpEquityDropAlert  = 10.0;  // Equity drop from peak alert (%)
input bool   InpAlertsOn         = true;  // Enable alerts

double BalanceBuf[], EquityBuf[];
double peakEquity = 0.0;
bool   marginWarned = false, dropWarned = false;

int OnInit()
  {
   SetIndexBuffer(0, BalanceBuf, INDICATOR_DATA);
   SetIndexBuffer(1, EquityBuf, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   ArraySetAsSeries(BalanceBuf, true);
   ArraySetAsSeries(EquityBuf, true);
   IndicatorSetString(INDICATOR_SHORTNAME, "PipAtlas Balance/Equity (records from attach time)");
   return(INIT_SUCCEEDED);
  }

/* v1.01: rewritten for MQL5 - the 1.00 build was MQL4 code (OnTick, AccountEquity, IndicatorShortName)
   that MetaTrader 5 cannot compile, and indicators receive OnCalculate, not OnTick. */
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
   if(rates_total < 1) return(0);
   if(prev_calculated == 0)
     {
      /* history before attach is unknown: leave it empty instead of inventing a curve */
      ArrayInitialize(BalanceBuf, EMPTY_VALUE);
      ArrayInitialize(EquityBuf, EMPTY_VALUE);
     }

   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(eq > peakEquity) peakEquity = eq;
   BalanceBuf[0] = AccountInfoDouble(ACCOUNT_BALANCE);
   EquityBuf[0]  = eq;

   if(!InpAlertsOn) return(rates_total);

   double mg = AccountInfoDouble(ACCOUNT_MARGIN);
   double ml = (mg > 0) ? eq / mg * 100.0 : 100000.0;
   if(ml < InpMarginLevelAlert)
     {
      if(!marginWarned) { Alert("PipAtlas: margin level ", DoubleToString(ml, 1), "% below ", DoubleToString(InpMarginLevelAlert, 1), "%"); marginWarned = true; }
     }
   else marginWarned = false;

   double drop = (peakEquity > 0) ? (peakEquity - eq) / peakEquity * 100.0 : 0.0;
   if(drop >= InpEquityDropAlert)
     {
      if(!dropWarned) { Alert("PipAtlas: equity down ", DoubleToString(drop, 1), "% from peak"); dropWarned = true; }
     }
   else dropWarned = false;

   return(rates_total);
  }
//+------------------------------------------------------------------+
