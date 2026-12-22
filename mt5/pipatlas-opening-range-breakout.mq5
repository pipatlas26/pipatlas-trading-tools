//+------------------------------------------------------------------+
//|                      PipAtlas - Opening Range Breakout.mq5       |
//|            MIT License - original PipAtlas code, education only  |
//+------------------------------------------------------------------+
#property copyright "PipAtlas - MIT"
#property link      "https://pipatlas.com"
#property version   "1.00"
#property description "Boxes the opening range of a session, extends its high/low and marks the first close outside it. Educational - test on demo."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    StartHour     = 8;              // Opening range start hour (server time)
input int    StartMinute   = 0;              // Opening range start minute
input int    RangeMinutes  = 30;             // Opening range length, minutes
input int    EndHour       = 17;             // Stop extending levels at this hour (server time)
input int    DaysBack      = 10;             // Days of history to draw
input bool   ShowTargets   = true;           // Draw targets one range-width beyond
input double TargetMult    = 1.0;            // Target distance, in range widths
input color  BoxColor      = clrSteelBlue;   // Opening range box
input color  UpColor       = clrSeaGreen;    // Upside break colour
input color  DownColor     = clrCrimson;     // Downside break colour
input bool   AlertOnBreak  = false;          // Alert on a new break (closed bar)

// Breaks are judged on CLOSED bars only (shift >= 1), so a drawn arrow never repaints.

string   Pref = "PA-ORB-";
datetime gLastBar = 0;
datetime gAlerted = 0;

int OnInit()
{
   gLastBar = 0;
   if(RangeMinutes < 1 || RangeMinutes > 600) return(INIT_PARAMETERS_INCORRECT);
   return(INIT_SUCCEEDED);
}
void OnDeinit(const int reason){ ObjectsDeleteAll(0, Pref); Comment(""); }

void Rect(string n, datetime t1, double p1, datetime t2, double p2, color c)
{
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
   ObjectMove(0, n, 0, t1, p1); ObjectMove(0, n, 1, t2, p2);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
}
void Seg(string n, datetime t1, datetime t2, double p, color c, int style)
{
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_TREND, 0, t1, p, t2, p);
   ObjectMove(0, n, 0, t1, p); ObjectMove(0, n, 1, t2, p);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_STYLE, style);
   ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
}
void Arrow(string n, datetime t, double p, bool up)
{
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_ARROW, 0, t, p);
   ObjectMove(0, n, 0, t, p);
   ObjectSetInteger(0, n, OBJPROP_ARROWCODE, up ? 233 : 234);
   ObjectSetInteger(0, n, OBJPROP_COLOR, up ? UpColor : DownColor);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, up ? ANCHOR_TOP : ANCHOR_BOTTOM);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
}

// Draw one day's opening range. Returns +1/-1 for a break on bar 1 (for alerts), else 0.
int DrawDay(datetime day)
{
   datetime t1 = day + StartHour * 3600 + StartMinute * 60;
   datetime t2 = t1 + RangeMinutes * 60;
   datetime tEnd = day + EndHour * 3600;
   if(tEnd <= t2) tEnd = t2 + 3600;
   if(t1 > iTime(_Symbol, _Period, 0)) return(0);

   int i = iBarShift(_Symbol, _Period, t1, false);
   if(i < 0) return(0);
   if(iTime(_Symbol, _Period, i) < t1) i--;                       // first bar at or after the range start
   double hi = -DBL_MAX, lo = DBL_MAX; int n = 0;
   while(i >= 0 && iTime(_Symbol, _Period, i) < t2){ hi = MathMax(hi, iHigh(_Symbol, _Period, i)); lo = MathMin(lo, iLow(_Symbol, _Period, i)); n++; i--; }
   if(n == 0) return(0);                         // no bars in the window (weekend / holiday)
   bool complete = (i >= 0);                     // a bar exists after the range closed

   string tag = Pref + TimeToString(day, TIME_DATE) + "-";
   Rect(tag + "box", t1, hi, t2, lo, BoxColor);
   datetime nowEdge = iTime(_Symbol, _Period, 0) + PeriodSeconds();
   datetime lineEnd = (tEnd < nowEdge) ? tEnd : nowEdge;
   if(!complete) return(0);
   Seg(tag + "hi", t2, lineEnd, hi, BoxColor, STYLE_SOLID);
   Seg(tag + "lo", t2, lineEnd, lo, BoxColor, STYLE_SOLID);
   if(ShowTargets)
   {
      double w = (hi - lo) * TargetMult;
      Seg(tag + "tu", t2, lineEnd, hi + w, UpColor, STYLE_DOT);
      Seg(tag + "td", t2, lineEnd, lo - w, DownColor, STYLE_DOT);
   }
   // first CLOSED bar after the range that closes outside it
   while(i >= 1 && iTime(_Symbol, _Period, i) < tEnd)
   {
      if(iClose(_Symbol, _Period, i) > hi){ Arrow(tag + "brk", iTime(_Symbol, _Period, i), iLow(_Symbol, _Period, i), true);  return(i == 1 ? 1 : 0); }
      if(iClose(_Symbol, _Period, i) < lo){ Arrow(tag + "brk", iTime(_Symbol, _Period, i), iHigh(_Symbol, _Period, i), false); return(i == 1 ? -1 : 0); }
      i--;
   }
   return(0);
}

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
   if(rates_total < 10) return(0);
   if(PeriodSeconds() > RangeMinutes * 60)
   {
      Comment("PipAtlas ORB: use a timeframe of ", RangeMinutes, " minutes or less");
      return(rates_total);
   }
   datetime t0 = iTime(_Symbol, _Period, 0);
   if(t0 == gLastBar && prev_calculated > 0) return(rates_total);
   gLastBar = t0;
   Comment("");

   datetime today = t0 - (t0 % 86400);
   int sig = 0;
   for(int d = DaysBack; d >= 0; d--)
   {
      int s = DrawDay(today - d * 86400);
      if(d == 0) sig = s;
   }
   datetime t1b = iTime(_Symbol, _Period, 1);
   if(AlertOnBreak && sig != 0 && gAlerted != t1b && prev_calculated > 0)
   {
      gAlerted = t1b;
      Alert("PipAtlas ORB: ", _Symbol, " closed ", (sig > 0 ? "above" : "below"), " the opening range - an observation, not a signal");
   }
   return(rates_total);
}
//+------------------------------------------------------------------+
