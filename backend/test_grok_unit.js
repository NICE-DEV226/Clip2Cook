require('dotenv').config();
const { analyzeText } = require('./src/services/groq.service');

const MOCK_TRANSCRIPTION = `
In this video, I'm going to show you how to make the perfect scrambled eggs. 
First, crack 3 eggs into a pan. Do not whisk them in a bowl. 
Add a knob of butter. Put the pan on medium heat.
Use a spatula to stir constantly. Do not stop stirring.
Take the pan off the heat occasionally to control the temperature.
When they are creamy and almost done, add a teaspoon of crème fraîche.
Season with salt and pepper at the very end. 
Garnish with some chopped chives. Serve on toast.
`;

async function testGrokUnit() {
    console.log('🧪 Starting Grok Unit Test (Text Analysis)...');

    try {
        const result = await analyzeText(MOCK_TRANSCRIPTION, 'en');

        console.log('\n✅ Grok Analysis Complete!');
        console.log('---------------------------------------------------');
        console.log('Recipe Name:', result.recipe_name);
        console.log('Ingredients:', JSON.stringify(result.ingredients, null, 2));
        console.log('Steps:', result.steps.length);
        console.log('Calories:', result.calories);
        console.log('---------------------------------------------------');

        if (result.recipe_name && result.ingredients.length > 0) {
            // Basic check for contents
            const hasEggs = result.ingredients.some(i => i.name.toLowerCase().includes('egg'));
            const hasButter = result.ingredients.some(i => i.name.toLowerCase().includes('butter'));

            if (hasEggs && hasButter) {
                console.log('✅ TEST PASSED: Grok successfully extracted recipe data from text.');
            } else {
                console.error('❌ TEST FAILED: Content mismatch.');
            }
        } else {
            console.error('❌ TEST FAILED: Result missing core data.');
        }
    } catch (error) {
        console.error('\n❌ TEST FAILED WITH ERROR:');
        console.error(error);
    }
}

testGrokUnit();
