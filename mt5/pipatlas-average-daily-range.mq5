//+------------------------------------------------------------------+
//|                        PipAtlas - Average Daily Range (ADR).mq5  |
//|            MIT License - original PipAtlas code, education only  |
//+------------------------------------------------------------------+
#property copyright "PipAtlas - MIT"
#property link      "https://pipatlas.com"
#property version   "1.00"
#property description "Average daily range in pips, today's range, share used, and ADR levels. Educational - test on demo."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int             AdrDays      = 14;             // ADR days (finished days only)
input bool            ShowLevels   = true;           // ADR levels (intraday charts)
input bool            ShowPanel    = true;           // Info panel
input color           UpperColor   = clrSeaGreen;    // Upper level colour
input color           LowerColor   = clrIndianRed;   // Lower level colour
input color           PanelColor   = clrSilver;      // Panel text colour
input ENUM_LINE_STYLE LineStyle    = STYLE_DOT;      // Line style
input int             AlertPercent = 0;              // Alert at % of ADR (0 = off)

// The ADR is the plain average of (high - low) over the last AdrDays FINISHED
// daily candles, so it never changes during the current day. The two levels
// are today's low + ADR and today's high - ADR, so they follow today's range.
// Days follow your broker's server clock.

string   Pref      = "PA-ADR-";
datetime gAlertDay = 0;

int  OnInit(){ gAlertDay = 0; return(INIT_SUCCEEDED); }
void OnDeinit(const int reason){ ObjectsDeleteAll(0, Pref); }

double PipSize(){ return((_Digits == 3 || _Digits == 5) ? _Point * 10.0 : _Point); }

bool CalcAdr(double &adr)
{
   if(AdrDays < 1) return(false);
   double sum = 0;
   for(int i = 1; i <= AdrDays; i++)
   {
      double h = iHigh(_Symbol, PERIOD_D1, i), l = iLow(_Symbol, PERIOD_D1, i);
      if(h <= 0 || l <= 0) return(false);              // daily history not loaded yet
      sum += h - l;
   }
   adr = sum / AdrDays;
   return(true);
}

void Level(const string tag, const double price, const color clr, const string text)
{
   string n = Pref + tag, lb = Pref + tag + "-L";
   datetime t1 = iTime(_Symbol, PERIOD_D1, 0);
   datetime t2 = iTime(_Symbol, _Period, 0) + PeriodSeconds() * 8;
   if(t1 == 0){ ObjectDelete(0, n); ObjectDelete(0, lb); return; }
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_TREND, 0, t1, price, t2, price);
   ObjectMove(0, n, 0, t1, price);
   ObjectMove(0, n, 1, t2, price);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, n, OBJPROP_STYLE, LineStyle);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   if(ObjectFind(0, lb) < 0) ObjectCreate(0, lb, OBJ_TEXT, 0, t2, price);
   ObjectMove(0, lb, 0, t2, price);
   ObjectSetString(0, lb, OBJPROP_TEXT, " " + text + " " + DoubleToString(price, _Digits));
   ObjectSetInteger(0, lb, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, lb, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, lb, OBJPROP_ANCHOR, ANCHOR_LEFT);
   ObjectSetInteger(0, lb, OBJPROP_SELECTABLE, false);
}

void Hide(const string tag){ ObjectDelete(0, Pref + tag); ObjectDelete(0, Pref + tag + "-L"); }

void PanelRow(const int row, const string text)
{
   string n = Pref + "P" + IntegerToString(row);
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, 14 + (2 - row) * 16);
   ObjectSetInteger(0, n, OBJPROP_COLOR, PanelColor);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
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
   if(rates_total < 2) return(0);
   double adr;
   if(!CalcAdr(adr)) return(0);                         // try again on the next tick
   double dHi = iHigh(_Symbol, PERIOD_D1, 0), dLo = iLow(_Symbol, PERIOD_D1, 0);
   if(dHi <= 0 || dLo <= 0) return(0);
   double rng = dHi - dLo, pip = PipSize();
   double used = adr > 0 ? rng / adr * 100.0 : 0;

   if(ShowLevels && _Period < PERIOD_D1)
   {
      Level("UP", dLo + adr, UpperColor, "ADR high");
      Level("DN", dHi - adr, LowerColor, "ADR low");
   }
   else { Hide("UP"); Hide("DN"); }

   if(ShowPanel && _Period <= PERIOD_D1)
   {
      PanelRow(0, "ADR(" + IntegerToString(AdrDays) + "): " + DoubleToString(adr / pip, 1) + " pips");
      PanelRow(1, "Today: " + DoubleToString(rng / pip, 1) + " pips");
      PanelRow(2, "Used: " + DoubleToString(used, 0) + "%");
   }
   else ObjectsDeleteAll(0, Pref + "P");

   datetime today = iTime(_Symbol, PERIOD_D1, 0);
   if(AlertPercent > 0 && used >= AlertPercent && gAlertDay != today)
   {
      gAlertDay = today;
      Alert("PipAtlas: ", _Symbol, " has used ", DoubleToString(used, 0), "% of its ", IntegerToString(AdrDays), "-day ADR - an observation, not a signal");
   }
   return(rates_total);
}
//+------------------------------------------------------------------+
