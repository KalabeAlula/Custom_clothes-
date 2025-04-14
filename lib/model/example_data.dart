class ExampleData {
  final String title;
  final String description;
  final String imagePath;

  ExampleData({
    required this.title,
    required this.description,
    required this.imagePath,
  });
}

final List<ExampleData> exampleData = [
  ExampleData(
    title: 'Custom T-Shirt',
    description: 'Design your own T-shirt with unique patterns and text.',
    imagePath: 'assets/images/custom_t-shirt.png',
  ),
  ExampleData(
    title: 'Hoodie Creator',
    description: 'Create personalized hoodies with various colors and designs.',
    imagePath: 'assets/images/hoodie_creator.png',
  ),
  ExampleData(
    title: 'Mug Designer',
    description: 'Print your favorite photos or quotes on custom mugs.',
    imagePath: 'assets/images/mug_designer.png',
  ),
  ExampleData(
    title: 'Tote Bag Maker',
    description: 'Design eco-friendly tote bags with custom graphics.',
    imagePath: 'assets/images/tote_bag_maker.png',
  ),
  ExampleData(
    title: 'Phone Case Designer',
    description: 'Create unique phone cases that reflect your style.',
    imagePath: 'assets/images/phone_case_designer.png',
  ),
  ExampleData(
    title: 'Pillow Designer',
    description: 'Design custom pillows for your home.',
    imagePath: 'assets/images/pillow_designer.png',
  ),
  ExampleData(
    title: 'Hat Designer',
    description: 'Design custom hats for your home.',
    imagePath: 'assets/images/hat_designer.png',
  ),
  ExampleData(
    title: 'Sweater Designer',
    description: 'Design custom sweaters for your home.',
    imagePath: 'assets/images/sweater_designer.png',
  ),
];
