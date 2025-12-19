import 'package:flutter/material.dart';

void main() {
runApp(MyStoreApp());
}

class MyStoreApp extends StatelessWidget {
@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
home: ProductListPage(),
);
}
}

// ==================== PRODUCT MODEL ====================
class Product {
final String name;
final String description;
final double price;
final String image;

Product(
{required this.name,
required this.description,
required this.price,
required this.image});
}

List<Product> products = [
Product(
name: "Smartphone",
description: "Latest 5G smartphone with 8GB RAM.",
price: 799.00,
image: "https://via.placeholder.com/150",
),
Product(
name: "Laptop",
description: "High performance laptop for work and gaming.",
price: 1200.00,
image: "https://via.placeholder.com/150",
),
Product(
name: "Headphones",
description: "Noise cancelling wireless headphones.",
price: 199.00,
image: "https://via.placeholder.com/150",
),
Product(
name: "Smartwatch",
description: "Track fitness, heart rate & notifications.",
price: 149.00,
image: "https://via.placeholder.com/150",
),
];

List<Product> cart = [];

// ==================== PRODUCT LIST PAGE ====================
class ProductListPage extends StatelessWidget {
addToCart(Product product, BuildContext context) {
cart.add(product);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text("${product.name} added to cart!")),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text("Online Store"),
actions: [
IconButton(
onPressed: () {
Navigator.push(
context, MaterialPageRoute(builder: (_) => CartPage()));
},
icon: Icon(Icons.shopping_cart))
],
),
body: ListView.builder(
itemCount: products.length,
itemBuilder: (context, index) {
final p = products[index];

          return Card(
            child: ListTile(
              leading: Image.network(p.image),
              title: Text(p.name),
              subtitle: Text("\$${p.price}"),
              trailing: IconButton(
                icon: Icon(Icons.add_shopping_cart),
                onPressed: () => addToCart(p, context),
              ),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ProductDetailPage(product: p)));
              },
            ),
          );
        },
      ),
    );
}
}

// ==================== PRODUCT DETAIL PAGE ====================
class ProductDetailPage extends StatelessWidget {
final Product product;

ProductDetailPage({required this.product});

addToCart(BuildContext context) {
cart.add(product);
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text("${product.name} added to cart!")));
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text(product.name)),
body: Padding(
padding: const EdgeInsets.all(20),
child: Column(
children: [
Image.network(product.image, height: 150),
SizedBox(height: 20),
Text(product.name,
style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
SizedBox(height: 10),
Text(product.description),
SizedBox(height: 20),
Text("\$${product.price}",
style: TextStyle(fontSize: 22, color: Colors.green)),
SizedBox(height: 20),
ElevatedButton(
onPressed: () => addToCart(context),
child: Text("Add to Cart"),
)
],
),
),
);
}
}

// ==================== CART PAGE ====================
class CartPage extends StatefulWidget {
@override
_CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
removeItem(Product product) {
cart.remove(product);
setState(() {});
}

@override
Widget build(BuildContext context) {
double total = 0;
for (var item in cart) {
total += item.price;
}

    return Scaffold(
      appBar: AppBar(title: Text("Your Cart")),
      body: cart.isEmpty
          ? Center(child: Text("Your cart is empty"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return ListTile(
                        leading: Image.network(item.image),
                        title: Text(item.name),
                        subtitle: Text("\$${item.price}"),
                        trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => removeItem(item)),
                      );
                    },
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(20),
                  child: Text("Total: \$${total.toStringAsFixed(2)}",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
    );
}
}
