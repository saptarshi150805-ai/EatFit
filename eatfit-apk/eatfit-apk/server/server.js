import express from 'express';
import cors from 'cors';

const KEY = process.env.GEMINI_API_KEY;
const TOKEN = process.env.APP_TOKEN || '';
const MODEL = process.env.MODEL || 'gemini-2.5-flash';
const app = express();
app.use(cors());
app.use(express.json({ limit: '8mb' }));

app.get('/', (_, res) => res.send('EatFit server running'));

app.post('/scan', async (req, res) => {
  try {
    if (TOKEN && req.get('x-app-token') !== TOKEN) return res.status(401).json({ error: 'unauthorized' });
    const { image, profile } = req.body || {};
    if (!image) return res.status(400).json({ error: 'no image' });
    const ctx = profile
      ? `Person: ${profile.w}kg, ${profile.h}cm, BMI ${profile.bmi} (${profile.cat}).`
      : 'Person weight/height unknown.';
    const prompt = `You are a nutrition analyst. The photo may contain MANY different foods/dishes (a thali, a table, a plate with sides, drinks, desserts). Identify EVERY separate food item visible; break composite dishes into their main ingredients. For each item give estimated grams and kcal. "total" must equal the sum of all item kcal. ${ctx}
Then design ONE healthier WHOLE MEAL (not a single food): 3 to 6 complementary items (e.g. protein + vegetables + whole grain + fruit/drink) whose total kcal is within about 10% of the scanned total, tuned to this person's weight/height/BMI. Give each meal item grams and kcal.
Reply ONLY JSON: {"name":str,"ingredients":[{"name":str,"grams":num,"kcal":num}],"total":num,"healthier_meal":{"name":str,"items":[{"name":str,"grams":num,"kcal":num}],"total":num,"why":str},"healthier":[str],"advice":str}. "healthier" = 2 short extra tips. If no food is visible, name "No food found" with total 0.`;
    const r = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
      {
        method: 'POST',
        headers: { 'x-goog-api-key': KEY, 'content-type': 'application/json' },
        body: JSON.stringify({
          contents: [{ parts: [
            { inline_data: { mime_type: 'image/jpeg', data: image } },
            { text: prompt } ] }],
          generationConfig: { responseMimeType: 'application/json' }
        })
      }
    );
    const data = await r.json();
    if (!r.ok) return res.status(502).json({ error: data });
    const text = (data.candidates?.[0]?.content?.parts || []).map(p => p.text || '').join('');
    const json = JSON.parse(text.slice(text.indexOf('{'), text.lastIndexOf('}') + 1));
    res.json(json);
  } catch (e) {
    res.status(500).json({ error: String(e) });
  }
});

app.listen(process.env.PORT || 3000, () => console.log('EatFit server up'));
