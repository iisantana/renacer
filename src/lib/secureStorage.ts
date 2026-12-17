import * as SecureStore from 'expo-secure-store';

import { createChunkedStorage } from './chunkedStorage';

/** Sesión cifrada con Android Keystore. */
export const secureStorage = createChunkedStorage(SecureStore);
