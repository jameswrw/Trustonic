//
//  MockConfig.swift
//  AppCore
//
//  Created by James Weatherley on 01/12/2026.
//

import Foundation

public enum MockConfig: String {
    
    enum MockConfigError: Error {
        case invalidJSON
    }
    
    case configTemplate =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "helpUrl":"https://example.com/help",
   "supportPhone":"+1-555-0100",
   "apps":[
      {
         "bundleId":"com.example.partner",
         "appStoreId":"id1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":true
      }
   ],
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":true
   }
}
"""
    
    case invalidAppStoreId =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "helpUrl":"https://example.com/help",
   "supportPhone":"+1-555-0100",
   "apps":[
      {
         "bundleId":"com.example.partner",
         "appStoreId":"id1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":false
      },
      {
         "bundleId":"com.example.partner",
         "appStoreId":"1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":false
      },
      {
         "bundleId":"com.example.partner",
         "appStoreId":"xy1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":true
      }
   ],
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":true
   }
}
"""
    
    case partnerAppWithoutStoreID =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "helpUrl":"https://example.com/help",
   "supportPhone":"+1-555-0100",
   "apps":[
      {
         "bundleId":"com.example.partner",
         "appStoreId":"id1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":false
      },
      {
         "bundleId":"com.example.partner",
         "appStoreId":"1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":false
      },
      {
         "bundleId":"com.example.partner",
         "urlScheme":"examplepartner://",
         "isHelpApp":true
      }
   ],
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":true
   }
}
"""
    case missingLanguage =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "helpUrl":"https://example.com/help",
   "supportPhone":"+1-555-0100",
   "apps":[
      {
         "bundleId":"com.example.partner",
         "appStoreId":"id1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":true
      }
   ],
   "strings":{
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle": "Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":true
   }
}
"""
    
    case onlySupportPhone =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "supportPhone":"+1-555-0100",
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":true
   }
}
"""
    
    case featureOff =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "helpUrl":"https://example.com/help",
   "supportPhone":"+1-555-0100",
   "apps":[
      {
         "bundleId":"com.example.partner",
         "appStoreId":"id1234567890",
         "urlScheme":"examplepartner://",
         "isHelpApp":true
      }
   ],
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":false
   }
}
"""
    
    case noApps =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "helpUrl":"https://example.com/help",
   "supportPhone":"+1-555-0100",
   "apps":[
   ],
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":true
   }
}
"""
    
    case noAction =
"""
{
   "version":<VERSION>,
   "defaultLanguage":"en",
   "strings":{
      "en":{
         "title":"Request help",
         "message":"Choose how to get help with your device.",
         "openApp":"Open partner app",
         "openPage":"Open help page",
         "callSupport":"Call support",
         "installTitle":"Install partner app",
         "installMessage":"To get help, install the partner app.",
         "installButton":"Install app",
         "unavailableTitle":"Help unavailable",
         "unavailableMessage":"Request help isn't available right now."
      },
      "es":{
         "title":"Solicitar ayuda",
         "message":"Elige cómo obtener ayuda con tu dispositivo.",
         "openApp":"Abrir la app asociada",
         "openPage":"Abrir la página de ayuda",
         "callSupport":"Llamar a soporte",
         "installTitle":"Instala la app asociada",
         "installMessage":"Para obtener ayuda, instala la app asociada.",
         "unavailableTitle":"Ayuda no disponible",
         "unavailableMessage":"Solicitar ayuda no está disponible en este momento."
      }
   },
   "features":{
      "requestHelp":false
   }
}
"""
    
    case invalidJSON = "Toto, I've a feeling we're not in Kansas anymore."
    
    /// Returns a valid configuration JSON string with the specified version.
    public static func validConfig(version: Int) -> String {
        Self.configTemplate.patchedVersion(version)
    }

    public func patchedVersion(_ version: Int) -> String {
        rawValue.replacingOccurrences(of: "<VERSION>", with: String(version))
    }
}
