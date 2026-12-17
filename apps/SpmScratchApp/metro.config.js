const path = require('path');
const { getDefaultConfig, mergeConfig } = require('@react-native/metro-config');

// packages/core is symlinked into node_modules, so Metro must watch it.
const packagesDir = path.resolve(__dirname, '../../packages/core');

/** @type {import('@react-native/metro-config').MetroConfig} */
const config = {
  watchFolders: [packagesDir],
  resolver: {
    nodeModulesPaths: [path.resolve(__dirname, 'node_modules')],
    blockList: [/packages\/core\/node_modules\/.*/],
  },
};

module.exports = mergeConfig(getDefaultConfig(__dirname), config);
