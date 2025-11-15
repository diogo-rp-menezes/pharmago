import React from 'react';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import SignUpScreen from '../screens/SignUpScreen';

// Define the type for the stack parameters
export type RootStackParamList = {
  SignUp: undefined;
  // Login: undefined; // To be added later
  // Home: undefined;
};

const Stack = createNativeStackNavigator<RootStackParamList>();

export const RootNavigator = () => {
  return (
    <Stack.Navigator>
      <Stack.Screen 
        name="SignUp" 
        component={SignUpScreen} 
        options={{ title: 'PharmaGo - Register' }} 
      />
      {/* Other screens like Login will be added here */}
    </Stack.Navigator>
  );
};
