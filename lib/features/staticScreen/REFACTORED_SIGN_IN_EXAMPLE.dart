/// EXAMPLE: Refactored SignInScreen with API Integration
/// 
/// This file shows the pattern for refactoring screens to use the new
/// services and providers architecture.
/// 
/// KEY CHANGES:
/// 1. Uses AuthProvider for authentication instead of hardcoded validation
/// 2. Displays real error messages from API responses
/// 3. Shows loading state (button disabled, spinner) during API call
/// 4. Properly handles success with navigation to MainScreen
/// 5. Uses Consumer widget to listen to AuthProvider changes
/// 
/// HOW TO APPLY THIS PATTERN:
/// 1. Identify all hardcoded data in the original screen
/// 2. Replace it with calls to the appropriate provider
/// 3. Wrap sections needing updates with Consumer<ProviderType>
/// 4. Show error.messages and loading states appropriately
/// 5. Test with actual API responses
/// 
/// EXAMPLE IMPLEMENTATION IN YOUR SIGN_IN SCREEN:
/// 
/// Before (Hardcoded):
///   void _handleLogin() {
///     if (_emailController.text == 'test@gmail.com' &&
///         _passwordController.text == '123456') {
///       Navigator.pushReplacement(...);
///     } else {
///       ScaffoldMessenger.of(context).showSnackBar(
///         SnackBar(content: Text('Sai tài khoản! Thử: test@gmail.com / 123456'))
///       );
///     }
///   }
/// 
/// After (API Integration):
///   void _handleLogin(BuildContext context) async {
///     final authProvider = context.read<AuthProvider>();
///     
///     if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
///       ScaffoldMessenger.of(context).showSnackBar(
///         SnackBar(content: Text('Please fill in all fields'))
///       );
///       return;
///     }
///     
///     final success = await authProvider.signIn(
///       email: _emailController.text.trim(),
///       password: _passwordController.text,
///     );
///     
///     if (success) {
///       Navigator.pushReplacement(context, 
///         MaterialPageRoute(builder: (_) => const MainScreen())
///       );
///     } else {
///       ScaffoldMessenger.of(context).showSnackBar(
///         SnackBar(content: Text(authProvider.error ?? 'Login failed'))
///       );
///     }
///   }
/// 
/// WIDGET STRUCTURE:
///   Scaffold(
///     body: Consumer<AuthProvider>(
///       builder: (context, authProvider, _) {
///         return Column(
///           children: [
///             // Normal UI elements
///             CustomTextField(...),
///             
///             // Button with loading state
///             ElevatedButton(
///               onPressed: authProvider.isLoading ? null : _handleLogin,
///               child: authProvider.isLoading 
///                 ? CircularProgressIndicator() 
///                 : Text('Sign In'),
///             ),
///             
///             // Error display
///             if (authProvider.error != null)
///               ErrorWidget(message: authProvider.error!),
///           ],
///         );
///       },
///     ),
///   )
/// 
/// PROVIDER USAGE:
/// - authProvider.signIn() - Returns true/false
/// - authProvider.error - Contains error message if failed
/// - authProvider.isLoading - True while API call is in progress
/// - authProvider.currentUser - The logged-in user data
/// - authProvider.isAuthenticated - True if user is logged in
/// 
/// For more examples, see the service classes in services/
/// and provider classes in providers/

