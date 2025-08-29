import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/quiz/quizcard.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });
}

class Quiz {
  final String title;
  final String category;
  final String description;
  final int points;
  final Color backgroundColor;
  final IconData icon;
  final List<QuizQuestion> questions;

  Quiz({
    required this.title,
    required this.category,
    required this.description,
    required this.points,
    required this.backgroundColor,
    required this.icon,
    required this.questions,
  });
}

class Quizzes extends StatelessWidget {
  Quizzes({super.key});

  // ✅ Unified quiz list with 3 categories
  final List<Quiz> allQuizzes =  [
    // Recycling & Waste Sorting
    Quiz(
      title: 'Recycling Basics',
      category: 'Recycling & Sorting',
      description: 'Test your knowledge on proper recycling and waste sorting',
      points: 50,
      backgroundColor: Color(0xFF4CAF50),
      icon: Icons.recycling,
      questions: [
        QuizQuestion(
          question: 'Which material can be recycled indefinitely without losing quality?',
          options: ['Paper', 'Plastic', 'Glass', 'Cardboard'],
          correctAnswerIndex: 2,
          explanation: 'Glass can be recycled endlessly without losing its purity or quality, making it one of the most sustainable materials.',
        ),
        QuizQuestion(
          question: 'What should you do before recycling plastic containers?',
          options: ['Leave them as is', 'Rinse them clean', 'Remove all labels', 'Crush them completely'],
          correctAnswerIndex: 1,
          explanation: 'Rinsing containers removes food residue that can contaminate other recyclables and jam sorting machinery.',
        ),
        QuizQuestion(
          question: 'Which type of plastic is most commonly accepted in recycling programs?',
          options: ['PET (#1)', 'PVC (#3)', 'PS (#6)', 'Other (#7)'],
          correctAnswerIndex: 0,
          explanation: 'PET (#1) plastics like water bottles are widely accepted and easily recycled into new products.',
        ),
        QuizQuestion(
          question: 'Pizza boxes with grease stains should be:',
          options: ['Recycled normally', 'Put in compost', 'Thrown in trash', 'Cleaned first'],
          correctAnswerIndex: 2,
          explanation: 'Grease-stained pizza boxes contaminate paper recycling. The grease cannot be removed during the recycling process.',
        ),
        QuizQuestion(
          question: 'What percentage of paper can typically be made from recycled content?',
          options: ['25%', '50%', '75%', '100%'],
          correctAnswerIndex: 3,
          explanation: 'Paper can be made from 100% recycled content, though fiber quality may decrease after multiple recycling cycles.',
        ),
      ],
    ),

    Quiz(
      title: 'Advanced Sorting',
      category: 'Recycling & Sorting',
      description: 'Master the art of proper waste separation and sorting',
      points: 75,
      backgroundColor: Color(0xFF2E7D32),
      icon: Icons.sort,
      questions: [
        QuizQuestion(
          question: 'E-waste should be disposed of:',
          options: ['Regular trash', 'Recycling bin', 'Special e-waste centers', 'Compost bin'],
          correctAnswerIndex: 2,
          explanation: 'Electronic waste contains harmful materials and valuable metals that require specialized processing facilities.',
        ),
        QuizQuestion(
          question: 'Which items belong in organic waste?',
          options: ['Fruit peels only', 'All food scraps', 'Food scraps + yard waste', 'Only vegetables'],
          correctAnswerIndex: 2,
          explanation: 'Organic waste includes all biodegradable materials: food scraps, yard waste, and other compostable materials.',
        ),
        QuizQuestion(
          question: 'Batteries should never be put in:',
          options: ['E-waste collection', 'Battery recycling', 'Regular trash', 'Special drop-off points'],
          correctAnswerIndex: 2,
          explanation: 'Batteries in regular trash can leak harmful chemicals and cause fires. They need special handling and recycling.',
        ),
        QuizQuestion(
          question: 'The "wishcycling" problem refers to:',
          options: ['Not recycling enough', 'Recycling too much', 'Putting non-recyclables in recycling', 'Wanting to recycle'],
          correctAnswerIndex: 2,
          explanation: 'Wishcycling means putting items in recycling hoping they can be recycled, even when they cannot, which contaminates the recycling stream.',
        ),
        QuizQuestion(
          question: 'Hazardous waste includes:',
          options: ['Paint and chemicals', 'Food waste', 'Paper products', 'Plastic containers'],
          correctAnswerIndex: 0,
          explanation: 'Hazardous waste like paint, chemicals, and batteries requires special disposal to prevent environmental contamination.',
        ),
      ],
    ),

    // Composting & Organic Waste
    Quiz(
      title: 'Composting 101',
      category: 'Composting & Organic',
      description: 'Learn the fundamentals of composting and organic waste',
      points: 60,
      backgroundColor: Color(0xFF8BC34A),
      icon: Icons.eco,
      questions: [
        QuizQuestion(
          question: 'What creates the ideal carbon to nitrogen ratio in compost?',
          options: ['Only green materials', 'Only brown materials', 'Equal parts green and brown', '3 parts brown to 1 part green'],
          correctAnswerIndex: 3,
          explanation: 'The ideal compost ratio is about 3:1 carbon (brown materials) to nitrogen (green materials) for proper decomposition.',
        ),
        QuizQuestion(
          question: 'Which item should NOT go in compost?',
          options: ['Banana peels', 'Coffee grounds', 'Cooked rice', 'Fallen leaves'],
          correctAnswerIndex: 2,
          explanation: 'Cooked foods can attract pests and create odors. Stick to raw fruit and vegetable scraps for home composting.',
        ),
        QuizQuestion(
          question: 'How often should you turn your compost pile?',
          options: ['Daily', 'Weekly', 'Every 2-3 weeks', 'Never'],
          correctAnswerIndex: 2,
          explanation: 'Turning every 2-3 weeks provides oxygen for decomposition while not disrupting the process too frequently.',
        ),
        QuizQuestion(
          question: 'Brown materials in composting include:',
          options: ['Grass clippings', 'Vegetable scraps', 'Dry leaves and paper', 'Fresh flowers'],
          correctAnswerIndex: 2,
          explanation: 'Brown materials are carbon-rich and dry, including fallen leaves, paper, cardboard, and dry plant matter.',
        ),
        QuizQuestion(
          question: 'Finished compost should look and smell like:',
          options: ['Dark, earthy soil', 'Original materials', 'Sweet and fruity', 'Wet and slimy'],
          correctAnswerIndex: 0,
          explanation: 'Mature compost resembles dark, crumbly soil with an earthy smell, indicating complete decomposition.',
        ),
      ],
    ),

    Quiz(
      title: 'Organic Waste Management',
      category: 'Composting & Organic',
      description: 'Advanced techniques for managing organic waste effectively',
      points: 80,
      backgroundColor: Color(0xFF689F38),
      icon: Icons.nature,
      questions: [
        QuizQuestion(
          question: 'Vermicomposting uses which creatures?',
          options: ['Bacteria only', 'Earthworms', 'Insects', 'Fungi only'],
          correctAnswerIndex: 1,
          explanation: 'Vermicomposting specifically uses earthworms to break down organic matter into nutrient-rich worm castings.',
        ),
        QuizQuestion(
          question: 'Food waste accounts for what percentage of municipal solid waste?',
          options: ['10-15%', '20-25%', '30-35%', '40-45%'],
          correctAnswerIndex: 2,
          explanation: 'Food waste typically comprises 30-35% of municipal solid waste, making it a major target for reduction efforts.',
        ),
        QuizQuestion(
          question: 'Bokashi composting involves:',
          options: ['High temperature', 'Fermentation process', 'Only fruit scraps', 'Outdoor piles only'],
          correctAnswerIndex: 1,
          explanation: 'Bokashi is a fermentation process using beneficial microorganisms to break down organic matter, including meat and dairy.',
        ),
        QuizQuestion(
          question: 'The best location for a compost bin is:',
          options: ['Full sun all day', 'Complete shade', 'Partial shade with drainage', 'Indoors only'],
          correctAnswerIndex: 2,
          explanation: 'Partial shade prevents the pile from drying out while good drainage prevents waterlogging and odors.',
        ),
        QuizQuestion(
          question: 'Green materials provide which essential element?',
          options: ['Carbon', 'Nitrogen', 'Phosphorus', 'Potassium'],
          correctAnswerIndex: 1,
          explanation: 'Green materials like fresh grass clippings and food scraps are nitrogen-rich and essential for microbial activity.',
        ),
      ],
    ),

    // Waste Reduction & Sustainability
    Quiz(
      title: 'Waste Reduction Strategies',
      category: 'Reduction & Sustainability',
      description: 'Discover effective ways to reduce waste in daily life',
      points: 65,
      backgroundColor: Color(0xFF00BCD4),
      icon: Icons.trending_down,
      questions: [
        QuizQuestion(
          question: 'The most effective waste management strategy is:',
          options: ['Recycling', 'Composting', 'Waste reduction', 'Incineration'],
          correctAnswerIndex: 2,
          explanation: 'Reducing waste at the source is most effective as it prevents waste generation entirely, requiring no processing or disposal.',
        ),
        QuizQuestion(
          question: 'Single-use plastics can be replaced with:',
          options: ['More plastic items', 'Reusable alternatives', 'Paper products only', 'Nothing'],
          correctAnswerIndex: 1,
          explanation: 'Reusable alternatives like metal straws, cloth bags, and glass containers eliminate the need for single-use plastics.',
        ),
        QuizQuestion(
          question: 'The average person generates how much waste per day?',
          options: ['1-2 pounds', '3-4 pounds', '4-5 pounds', '6-7 pounds'],
          correctAnswerIndex: 2,
          explanation: 'The average person in developed countries generates 4-5 pounds of waste daily, much of which could be reduced or diverted.',
        ),
        QuizQuestion(
          question: 'Buying in bulk helps reduce waste by:',
          options: ['Creating more waste', 'Reducing packaging', 'Increasing consumption', 'Nothing'],
          correctAnswerIndex: 1,
          explanation: 'Bulk purchases reduce per-unit packaging waste and often come in more sustainable, reusable containers.',
        ),
        QuizQuestion(
          question: 'The concept of "planned obsolescence" refers to:',
          options: ['Products lasting forever', 'Natural product failure', 'Designing products to fail', 'Recycling programs'],
          correctAnswerIndex: 2,
          explanation: 'Planned obsolescence intentionally designs products with limited lifespans to encourage frequent replacement and consumption.',
        ),
      ],
    ),

    Quiz(
      title: 'Sustainable Living',
      category: 'Reduction & Sustainability',
      description: 'Master sustainable practices for a zero-waste lifestyle',
      points: 90,
      backgroundColor: Color(0xFF0097A7),
      icon: Icons.public,
      questions: [
        QuizQuestion(
          question: 'Zero waste living aims to:',
          options: ['Reduce waste by 50%', 'Send nothing to landfills', 'Only recycle materials', 'Use more biodegradable items'],
          correctAnswerIndex: 1,
          explanation: 'Zero waste is a philosophy aiming to send nothing to landfills through reduction, reuse, recycling, and composting.',
        ),
        QuizQuestion(
          question: 'The circular economy model focuses on:',
          options: ['Linear consumption', 'Keeping materials in use', 'Increasing production', 'More landfills'],
          correctAnswerIndex: 1,
          explanation: 'The circular economy keeps materials in use through design, maintenance, reuse, and recycling, eliminating waste.',
        ),
        QuizQuestion(
          question: 'Microplastics are primarily created by:',
          options: ['New plastic production', 'Breakdown of larger plastics', 'Natural processes', 'Recycling'],
          correctAnswerIndex: 1,
          explanation: 'Microplastics form when larger plastic items break down due to weathering, use, and environmental exposure.',
        ),
        QuizQuestion(
          question: 'The most sustainable packaging option is:',
          options: ['Biodegradable plastic', 'Recycled paper', 'No packaging', 'Glass containers'],
          correctAnswerIndex: 2,
          explanation: 'No packaging eliminates all environmental impacts associated with production, transportation, and disposal of packaging materials.',
        ),
        QuizQuestion(
          question: 'Extended Producer Responsibility means:',
          options: ['Consumers handle all waste', 'Producers manage product lifecycle', 'Government handles everything', 'No one is responsible'],
          correctAnswerIndex: 1,
          explanation: 'EPR makes producers responsible for their products throughout the entire lifecycle, including disposal and recycling.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _buildQuizzesSection(context);
  }

  Widget _buildQuizzesSection(BuildContext context) {
    // Group quizzes by category
    Map<String, List<Quiz>> quizzesByCategory = {};
    for (var quiz in allQuizzes) {
      if (!quizzesByCategory.containsKey(quiz.category)) {
        quizzesByCategory[quiz.category] = [];
      }
      quizzesByCategory[quiz.category]!.add(quiz);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Knowledge Quizzes',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to full quiz list if needed
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Categories and their quizzes
        ...quizzesByCategory.entries.map((entry) {
          String category = entry.key;
          List<Quiz> categoryQuizzes = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Title
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),

              // Horizontal quiz cards for this category
              SizedBox(
                height: 260,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: categoryQuizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = categoryQuizzes[index];
                    return QuizCard(quiz: quiz);
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        }),
      ],
    );
  }
}