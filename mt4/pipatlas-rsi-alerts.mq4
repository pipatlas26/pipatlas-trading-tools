//+------------------------------------------------------------------+
//|                                    PipAtlas RSI Alerts (.mq4)    |
//|                     Copyright 2026 PipAtlas · MIT License        |
//|  Original free indicator: RSI sub-window + OB/OS cross alerts.   |
//|  EDUCATION ONLY — compile in MetaEditor 4.                       |
//+------------------------------------------------------------------+
#property copyright "PipAtlas"
#property link      "https://pipatlas.com"
#property version   "1.01"
#property strict
#property indicator_separate_window
#property indicator_buffers 1

input int    InpRSIPeriod = 14;    // RSI period
input double InpUpper     = 70.0;  // Overbought level
input double InpLower     = 30.0;  // Oversold level
input bool   InpAlerts    = true;  // Alert on level cross

double RsiBuf[];

int OnInit()
  {
   SetIndexBuffer(0, RsiBuf);
   SetIndexStyle(0, DRAW_LINE, EMPTY, 2, clrTeal);
   SetIndexLabel(0, "RSI");
   SetLevelStyle(DRAW_LINE, STYLE_DOT, clrSilver);
   SetLevelValue(0, InpUpper);
   SetLevelValue(1, InpLower);
   IndicatorShortName("PipAtlas RSI (" + IntegerToString(InpRSIPeriod) + ")");
   return INIT_SUCCEEDED;
  }

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   /* v1.01: MT4 buffers are timeseries (index 0 = newest bar). 1.00 wrote the RSI into the
      oldest few bars only, so the window stayed empty. */
   ArraySetAsSeries(RsiBuf, true);
   ArraySetAsSeries(time, true);
   if(rates_total < InpRSIPeriod + 3) return 0;
   int limit = (prev_calculated == 0) ? rates_total - InpRSIPeriod - 1 : MathMin(rates_total - prev_calculated + 1, rates_total - 1);
   for(int i = limit; i >= 0; i--)
      RsiBuf[i] = iRSI(NULL, 0, InpRSIPeriod, PRICE_CLOSE, i);
   static datetime lastAlert = 0;
   /* alert on the last CLOSED bar (1 vs 2), never on history */
   if(InpAlerts && prev_calculated > 0 && time[1] != lastAlert)
     {
      double r1 = RsiBuf[2], r0 = RsiBuf[1];
      bool up = (r1 <= InpUpper && r0 > InpUpper);
      bool dn = (r1 >= InpLower && r0 < InpLower);
      if(up || dn)
        {
         Alert(_Symbol, ": RSI ", up ? "crossed ABOVE overbought" : "crossed BELOW oversold");
         lastAlert = time[1];
        }
     }
   return rates_total;
  }
