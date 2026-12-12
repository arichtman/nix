{
  "plugins": [
    {
      "DataStore": {
        "sql": [
          {
            "plugin_data": [
              {
                "connection_string": "./.data/datastore.sqlite3",
                "database_type": "sqlite3"
              }
            ]
          }
        ]
      },
      "KeyManager": {
        "memory": [
          {
            "plugin_data": [
              {}
            ]
          }
        ]
      },
      "NodeAttestor": {
        "join_token": [
          {
            "plugin_data": [
              {}
            ]
          }
        ]
      },
      "UpstreamAuthority": {
        "disk": [
          {
            "plugin_data": [
              {
                "cert_file_path": "./conf/server/dummy_upstream_ca.crt",
                "key_file_path": "./conf/server/dummy_upstream_ca.key"
              }
            ]
          }
        ],
        "ejbca": [
          {
            "plugin_data": [
              {
                "account_binding_id": "abc123",
                "ca_cert_path": "/path/to/ca_cert.pem",
                "ca_name": "Fake-Sub-CA",
                "certificate_profile_name": "fakeSubCACP",
                "client_cert_key_path": "/path/to/client_key.pem",
                "client_cert_path": "/path/to/client_cert.pem",
                "end_entity_name": "",
                "end_entity_profile_name": "fakeSpireIntermediateCAEEP",
                "hostname": "ejbca.example.com"
              }
            ]
          }
        ]
      }
    }
  ],
  "server": [
    {
      "bind_address": "127.0.0.1",
      "bind_port": "8081",
      "ca_subject": [
        {
          "common_name": "",
          "country": [
            "US"
          ],
          "organization": [
            "SPIFFE"
          ]
        }
      ],
      "data_dir": "./.data",
      "federation": [
        {
          "bundle_endpoint": [
            {
              "address": "0.0.0.0",
              "port": 8443,
              "profile": {
                "https_web": [
                  {
                    "acme": [
                      {
                        "domain_name": "example.org",
                        "email": "some@mail.com"
                      }
                    ]
                  }
                ]
              },
              "refresh_hint": "5m"
            }
          ],
          "federates_with": {
            "domain1.test": [
              {
                "bundle_endpoint_profile": {
                  "https_spiffe": [
                    {
                      "endpoint_spiffe_id": "spiffe://example.com/spire/server"
                    }
                  ]
                },
                "bundle_endpoint_url": "https://example.com/global/bundle.json"
              }
            ]
          }
        }
      ],
      "trust_domain": "example.org"
    }
  ]
}
