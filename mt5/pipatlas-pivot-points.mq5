//+------------------------------------------------------------------+
//|                      PipAtlas - Pivot Points (Classic).mq5       |
//|            MIT License - original PipAtlas code, education only  |
//+------------------------------------------------------------------+
#property copyright "PipAtlas - MIT"
#property link      "https://pipatlas.com"
#property version   "1.00"
#property description "Classic floor pivots (P, R1-R3, S1-S3) from the previous day, week or month. Educational - test on demo."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input ENUM_TIMEFRAMES PivotPeriod = PERIOD_D1;      // Pivot period (D1, W1 or MN1)
input int             Periods     = 3;              // Periods to draw (1 = current only)
input bool            ShowR3S3    = true;           // Show R3 and S3
input bool            ShowLabels  = true;           // Labels at the right edge
input color           PivotColor  = clrGoldenrod;   // Pivot colour
input color           ResColor    = clrIndianRed;   // Resistance colour
input color           SupColor    = clrSeaGreen;    // Support colour
input ENUM_LINE_STYLE LineStyle   = STYLE_SOLID;    // Line style

// Levels come from the FINISHED previous period (high, low, close), so they
// never change during the current period. Days follow your broker's server clock.
//   P  = (H + L + C) / 3
//   R1 = 2P - L      S1 = 2P - H
//   R2 = P + (H - L) S2 = P - (H - L)
//   R3 = H + 2(P - L) S3 = L - 2(H - P)

string Pref = "PA-PIV-";

int  OnInit(){ return(INIT_SUCCEEDED); }
void OnDeinit(const int reason){ ObjectsDeleteAll(0, Pref); }

void Seg(const int k, const string tag, const double price, const datetime t1, const datetime t2, const color clr, const bool label)
{
   string n = Pref + IntegerToString(k) + "-" + tag, lb = n + "-L";
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_TREND, 0, t1, price, t2, price);
   ObjectMove(0, n, 0, t1, price);
   ObjectMove(0, n, 1, t2, price);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, n, OBJPROP_STYLE, LineStyle);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   if(!label){ ObjectDelete(0, lb); return; }
   if(ObjectFind(0, lb) < 0) ObjectCreate(0, lb, OBJ_TEXT, 0, t2, price);
   ObjectMove(0, lb, 0, t2, price);
   ObjectSetString(0, lb, OBJPROP_TEXT, " " + tag + " " + DoubleToString(price, _Digits));
   ObjectSetInteger(0, lb, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, lb, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, lb, OBJPROP_ANCHOR, ANCHOR_LEFT);
   ObjectSetInteger(0, lb, OBJPROP_SELECTABLE, false);
}

void Drop(const int k, const string tag){ string n = Pref + IntegerToString(k) + "-" + tag; ObjectDelete(0, n); ObjectDelete(0, n + "-L"); }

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
   if(rates_total < 2) return(0);
   if(PeriodSeconds(_Period) >= PeriodSeconds(PivotPeriod)){ ObjectsDeleteAll(0, Pref); return(rates_total); }   // chart is not faster than the pivot period
   int n = MathMax(1, MathMin(Periods, 50));
   for(int i = 0; i < n; i++)
   {
      double h = iHigh(_Symbol, PivotPeriod, i + 1), l = iLow(_Symbol, PivotPeriod, i + 1), c = iClose(_Symbol, PivotPeriod, i + 1);
      datetime t1 = iTime(_Symbol, PivotPeriod, i);
      if(h <= 0 || l <= 0 || c <= 0 || t1 == 0){ if(i == 0) return(0); break; }   // history not loaded yet
      datetime t2 = (i == 0) ? iTime(_Symbol, _Period, 0) + PeriodSeconds() * 8 : iTime(_Symbol, PivotPeriod, i - 1);
      bool lab = ShowLabels && i == 0;
      double p = (h + l + c) / 3.0, r = h - l;
      Seg(i, "P",  p,             t1, t2, PivotColor, lab);
      Seg(i, "R1", 2.0 * p - l,   t1, t2, ResColor,   lab);
      Seg(i, "S1", 2.0 * p - h,   t1, t2, SupColor,   lab);
      Seg(i, "R2", p + r,         t1, t2, ResColor,   lab);
      Seg(i, "S2", p - r,         t1, t2, SupColor,   lab);
      if(ShowR3S3)
      {
         Seg(i, "R3", h + 2.0 * (p - l), t1, t2, ResColor, lab);
         Seg(i, "S3", l - 2.0 * (h - p), t1, t2, SupColor, lab);
      }
      else { Drop(i, "R3"); Drop(i, "S3"); }
   }
   return(rates_total);
}
//+------------------------------------------------------------------+
