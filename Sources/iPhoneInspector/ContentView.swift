SpecCard(icon: "cpu", title: "Процессор", value: info.processorName, accent: .purple)
                        SpecCard(icon: "memorychip", title: "ОЗУ (RAM)", value: info.ramAmount, accent: .orange)
                        SpecCard(icon: "internaldrive", title: "Память", value: info.totalStorage, subtitle: info.freeStorage, accent: .cyan)
                    }
                    
                    Button(action: {
                        withAnimation { info.refreshData() }
                    }) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Обновить данные")
                        }
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal)
            }
        }
    }
}

struct SpecCard: View {
    let icon: String
    let title: String
    let value: String
    var subtitle: String? = nil
    let accent: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(accent)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            if let sub = subtitle {
                Text(sub)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(white: 0.08))
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
}
