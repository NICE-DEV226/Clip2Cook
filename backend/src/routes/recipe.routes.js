const spoonacularService = require('../services/spoonacular.service');

async function recipeRoutes(fastify, options) {
    // GET /api/v1/recipes/search
    fastify.get('/search', {
        schema: {
            querystring: {
                type: 'object',
                properties: {
                    q: { type: 'string' },
                    cuisine: { type: 'string' },
                    diet: { type: 'string' },
                    type: { type: 'string' },
                    includeIngredients: { type: 'string' },
                    number: { type: 'integer', default: 10 }
                }
            }
        }
    }, async (request, reply) => {
        const { q, cuisine, diet, type, includeIngredients, number } = request.query;

        try {
            const results = await spoonacularService.searchRecipes({
                query: q || '',
                cuisine,
                diet,
                type,
                includeIngredients,
                number
            });
            return results;
        } catch (error) {
            reply.status(502).send({
                success: false,
                error: { code: 'SPOONACULAR_ERROR', message: error.message }
            });
        }
    });

    // GET /api/v1/recipes/spoonacular/:id
    fastify.get('/spoonacular/:id', async (request, reply) => {
        const { id } = request.params;

        try {
            const details = await spoonacularService.getRecipeDetails(id);
            return details;
        } catch (error) {
            reply.status(502).send({
                success: false,
                error: { code: 'SPOONACULAR_ERROR', message: error.message }
            });
        }
    });
}

module.exports = recipeRoutes;
